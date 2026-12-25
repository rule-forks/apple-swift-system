// This source file is part of the Swift System open source project
//
// Copyright (c) 2023 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// Changed from apple/swift-system 1.9.1: the ring is rule.codes' Linux.Kernel.IO.Uring, in IORingEngine.swift.

#if compiler(>=6.2) && $Lifetimes
    #if os(Linux)

        internal import CSystemIOUring
        #if canImport(Glibc)
            public import Glibc
        #elseif canImport(Musl)
            public import Musl
        #endif

        extension UnsafeMutableRawBufferPointer {
            func to_iovec() -> iovec {
                unsafe iovec(iov_base: baseAddress, iov_len: count)
            }
        }

        @usableFromInline
        internal final class PendingPathBuffers {
            @usableFromInline
            var paths: [FilePath] = []

            init(reservedCapacity: Int) {
                paths.reserveCapacity(reservedCapacity)
            }

            @usableFromInline
            func pin(_ path: FilePath) -> UnsafePointer<CInterop.PlatformChar> {
                paths.append(path)
                guard let last = paths.last else { preconditionFailure("the path was just appended") }
                return unsafe last.withPlatformString { unsafe $0 }
            }

            @usableFromInline
            func clear() {
                paths.removeAll(keepingCapacity: true)
            }
        }

        @usableFromInline
        @safe internal final class RegisteredLists {
            @usableFromInline var files: [UInt32] = []
            @usableFromInline var buffers: [iovec] = unsafe []
        }

        public struct IORing: ~Copyable {
            @usableFromInline let _engine: IORingEngine

            @usableFromInline let _registered: RegisteredLists

            @usableFromInline let _pendingPathBuffers: PendingPathBuffers

            var features = Features(rawValue: 0)

            public struct RegisteredResource<T> {
                public typealias Resource = T
                @usableFromInline let resource: T
                public let index: Int

                @inlinable internal init(
                    resource: T,
                    index: Int
                ) {
                    self.resource = resource
                    self.index = index
                }
            }

            public typealias RegisteredFile = RegisteredResource<UInt32>
            public typealias RegisteredBuffer = RegisteredResource<iovec>

            public struct SetupFlags: OptionSet, RawRepresentable, Hashable {
                public var rawValue: UInt32

                @inlinable public init(rawValue: UInt32) {
                    self.rawValue = rawValue
                }
                @inlinable public static var pollCompletions: SetupFlags { .init(rawValue: UInt32(1) << 0) }
                @inlinable public static var pollSubmissions: SetupFlags { .init(rawValue: UInt32(1) << 1) }
                @inlinable public static var clampMaxEntries: SetupFlags { .init(rawValue: UInt32(1) << 4) }
                @inlinable public static var startDisabled: SetupFlags { .init(rawValue: UInt32(1) << 6) }
                @inlinable public static var continueSubmittingOnError: SetupFlags { .init(rawValue: UInt32(1) << 7) }
                @inlinable public static var singleSubmissionThread: SetupFlags { .init(rawValue: UInt32(1) << 12) }
                @inlinable public static var deferRunningTasks: SetupFlags { .init(rawValue: UInt32(1) << 13) }
            }

            public init(queueDepth: UInt32, flags: SetupFlags = []) throws(Errno) {
                let engine = try IORingEngine(queueDepth: queueDepth, flags: flags)
                self.features = engine.features
                self._registered = RegisteredLists()
                self._pendingPathBuffers = PendingPathBuffers(reservedCapacity: engine.freeCount)
                self._engine = engine
            }

            @inlinable
            internal func _blockingConsumeCompletionGuts<Err: Swift.Error>(
                minimumCount: UInt32,
                maximumCount: UInt32,
                timeout: Duration? = nil,
                consumer: (consuming IORing.Completion?, Errno?, Bool) throws(Err) -> Void
            ) throws(Err) {
                var count = 0
                while let completion = tryConsumeCompletion() {
                    count += 1
                    let error = completion.error
                    try consumer(completion, error, false)
                    if count == maximumCount {
                        try consumer(nil, nil, true)
                        return
                    }
                }

                if count < minimumCount {
                    if !_engine.wait(count: minimumCount - UInt32(count), timeout: timeout) {
                        try consumer(nil, .timeout, true)
                        return
                    }
                    var count = 0
                    while let completion = tryConsumeCompletion() {
                        count += 1
                        let error = completion.error
                        try consumer(completion, error, false)
                        if count == maximumCount {
                            break
                        }
                    }
                }
                try consumer(nil, nil, true)
            }

            @inlinable
            internal func _blockingConsumeOneCompletion(
                timeout: Duration? = nil
            ) throws(Errno) -> Completion {
                var result: Completion? = nil
                try _blockingConsumeCompletionGuts(minimumCount: 1, maximumCount: 1, timeout: timeout) {
                    (completion: consuming Completion?, error, _) throws(Errno) in
                    if let completion {
                        result = consume completion
                    } else if let error {
                        throw error
                    }
                }
                guard let value = result.take() else { preconditionFailure("the body ran once and set the result") }
                return value
            }

            @inlinable
            public func blockingConsumeCompletion(
                timeout: Duration? = nil
            ) throws(Errno) -> Completion {
                try _blockingConsumeOneCompletion(timeout: timeout)
            }

            @inlinable
            public func blockingConsumeCompletions<Err: Swift.Error>(
                minimumCount: UInt32 = 1,
                timeout: Duration? = nil,
                consumer: (consuming Completion?, Errno?, Bool) throws(Err) -> Void
            ) throws(Err) {
                try _blockingConsumeCompletionGuts(
                    minimumCount: minimumCount,
                    maximumCount: UInt32.max,
                    timeout: timeout,
                    consumer: consumer
                )
            }

            @inlinable
            public func tryConsumeCompletion() -> Completion? {
                guard let raw = _engine.take() else { return nil }
                return Completion(rawValue: raw)
            }

            public mutating func registerEventFD(_ descriptor: FileDescriptor) throws(Errno) {
                try _engine.register(eventDescriptor: descriptor)
            }

            public mutating func unregisterEventFD() throws(Errno) {
                try _engine.unregisterEventDescriptor()
            }

            public mutating func registerFileSlots(count: Int) throws(Errno) -> RegisteredResources<RegisteredFile.Resource> {
                precondition(_registered.files.isEmpty)
                precondition(count < UInt32.max)
                guard try _supportsOperation(SWIFT_IORING_OP_LINKAT) else {
                    throw Errno.notSupported
                }
                try _engine.register(emptyFiles: count)
                _registered.files = [UInt32](repeating: UInt32.max, count: count)
                return registeredFileSlots
            }

            internal func _supportsOperation(_ operation: swift_io_uring_op) throws(Errno) -> Bool {
                try _engine.supports(operation)
            }

            public func unregisterFiles() throws(Errno) {
                try _engine.unregisterFiles()
                _registered.files = []
            }

            @inlinable
            public var registeredFileSlots: RegisteredResources<RegisteredFile.Resource> {
                RegisteredResources(resources: _registered.files)
            }

            public mutating func registerBuffers(
                _ buffers: some Swift.Collection<UnsafeMutableRawBufferPointer>
            ) throws(Errno)
                -> RegisteredResources<RegisteredBuffer.Resource>
            {
                precondition(buffers.count < UInt32.max)
                unsafe precondition(_registered.buffers.isEmpty)
                try _engine.register(buffers: buffers)
                unsafe _registered.buffers = unsafe buffers.map { unsafe $0.to_iovec() }
                return unsafe registeredBuffers
            }

            @inlinable
            public mutating func registerBuffers(
                _ buffers: UnsafeMutableRawBufferPointer...
            ) throws(Errno)
                -> RegisteredResources<RegisteredBuffer.Resource>
            {
                unsafe try registerBuffers(buffers)
            }

            public struct RegisteredResources<T>: RandomAccessCollection {
                @usableFromInline let resources: [T]

                @inlinable public var startIndex: Int { 0 }
                @inlinable public var endIndex: Int { resources.endIndex }
                @inlinable init(resources: [T]) {
                    self.resources = resources
                }
                @inlinable public subscript(position: Int) -> RegisteredResource<T> {
                    RegisteredResource(resource: resources[position], index: position)
                }
                @inlinable public subscript(position: UInt16) -> RegisteredResource<T> {
                    RegisteredResource(resource: resources[Int(position)], index: Int(position))
                }
            }

            @inlinable
            public var registeredBuffers: RegisteredResources<RegisteredBuffer.Resource> {
                unsafe RegisteredResources(resources: _registered.buffers)
            }

            public func unregisterBuffers() throws(Errno) {
                try _engine.unregisterBuffers()
                unsafe _registered.buffers = unsafe []
            }

            @inlinable
            public func submitPreparedRequests() throws(Errno) {
                try _engine.submit()
                _pendingPathBuffers.clear()
            }

            @inlinable
            public func submitPreparedRequestsAndConsumeCompletions<Err: Swift.Error>(
                minimumCount: UInt32 = 1,
                timeout: Duration? = nil,
                consumer: (consuming Completion?, Errno?, Bool) throws(Err) -> Void
            ) throws(Err) {
                do {
                    try submitPreparedRequests()
                } catch let e {
                    try consumer(nil, e, true)
                }
                try blockingConsumeCompletions(
                    minimumCount: minimumCount,
                    timeout: timeout,
                    consumer: consumer
                )
            }

            @inlinable
            public mutating func prepare(request: __owned Request) -> Bool {
                guard _engine.freeCount >= 1 else {
                    return false
                }
                _engine.push(request.makeRawRequest(pathBuffers: _pendingPathBuffers))
                return true
            }

            @inlinable
            mutating func prepare(linkedRequests: some BidirectionalCollection<Request>) -> Bool {
                guard linkedRequests.count > 0 else {
                    return true
                }
                guard _engine.freeCount >= linkedRequests.count else {
                    return false
                }
                guard let last = linkedRequests.last else { preconditionFailure("linked requests are not empty here") }
                for req in linkedRequests.dropLast() {
                    var raw = req.makeRawRequest(pathBuffers: _pendingPathBuffers)
                    raw.linkToNextRequest()
                    _engine.push(raw)
                }
                _engine.push(last.makeRawRequest(pathBuffers: _pendingPathBuffers))
                return true
            }

            @inlinable
            public mutating func prepare(linkedRequests: Request...) -> Bool {
                prepare(linkedRequests: linkedRequests)
            }

            @inlinable
            public mutating func submit(linkedRequests: Request...) throws(Errno) -> Bool {
                if !prepare(linkedRequests: linkedRequests) {
                    return false
                }
                try submitPreparedRequests()
                return true
            }

            public struct Features: OptionSet, RawRepresentable, Hashable {
                public let rawValue: UInt32

                @inlinable public init(rawValue: UInt32) {
                    self.rawValue = rawValue
                }

                @inlinable public static var nonDroppingCompletions: Features { .init(rawValue: UInt32(1) << 1) }
                @inlinable public static var stableSubmissions: Features { .init(rawValue: UInt32(1) << 2) }
                @inlinable public static var currentFilePosition: Features { .init(rawValue: UInt32(1) << 3) }
                @inlinable public static var assumingTaskCredentials: Features { .init(rawValue: UInt32(1) << 4) }
                @inlinable public static var fastPolling: Features { .init(rawValue: UInt32(1) << 5) }
                @inlinable public static var epoll32BitFlags: Features { .init(rawValue: UInt32(1) << 6) }
                @inlinable public static var pollNonFixedFiles: Features { .init(rawValue: UInt32(1) << 7) }
                @inlinable public static var extendedArguments: Features { .init(rawValue: UInt32(1) << 8) }
                @inlinable public static var nativeWorkers: Features { .init(rawValue: UInt32(1) << 9) }
                @inlinable public static var resourceTags: Features { .init(rawValue: UInt32(1) << 10) }
                @inlinable public static var allowsSkippingSuccessfulCompletions: Features { .init(rawValue: UInt32(1) << 11) }
                @inlinable public static var improvedLinkedFiles: Features { .init(rawValue: UInt32(1) << 12) }
                @inlinable public static var registerRegisteredRings: Features { .init(rawValue: UInt32(1) << 13) }
                @inlinable public static var minimumTimeout: Features { .init(rawValue: UInt32(1) << 15) }
                @inlinable public static var bundledSendReceive: Features { .init(rawValue: UInt32(1) << 14) }
            }

            public var supportedFeatures: Features {
                return features
            }
        }

        extension IORing.RegisteredBuffer {
            @unsafe @inlinable public var unsafeBuffer: UnsafeMutableRawBufferPointer {
                return unsafe .init(start: resource.iov_base, count: resource.iov_len)
            }

            @inlinable public var mutableBytes: MutableRawSpan {
                @_lifetime(&self)
                mutating get {
                    let span = unsafe MutableRawSpan(_unsafeBytes: unsafeBuffer)
                    return unsafe _overrideLifetime(span, mutating: &self)
                }
            }

            @inlinable public var bytes: RawSpan {
                let span = unsafe RawSpan(_unsafeBytes: UnsafeRawBufferPointer(unsafeBuffer))
                return unsafe _overrideLifetime(span, borrowing: self)
            }
        }
    #endif
#endif
