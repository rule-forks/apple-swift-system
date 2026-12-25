/*
 This source file is part of the Swift System open source project

 Copyright (c) 2023 - 2026 Apple Inc. and the Swift System project authors
 Licensed under Apache License v2.0 with Runtime Library Exception

 See https://swift.org/LICENSE.txt for license information
*/

// Changed from apple/swift-system 1.9.1: the ring is rule.codes' Linux.Kernel.IO.Uring, in IORingEngine.swift.

#if compiler(>=6.2) && $Lifetimes
#if os(Linux)

public import CSystemIOUring
#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

extension UnsafeMutableRawBufferPointer {
    func to_iovec() -> iovec {
        iovec(iov_base: baseAddress, iov_len: count)
    }
}

/// Owns the FilePaths whose interior pointers have been written into pending
/// SQEs. The kernel copies SQE-referenced data out during `io_uring_enter` (due to
/// `IORING_FEAT_SUBMIT_STABLE`), so the paths only need to live across the prepare->submit gap
/// This is a class purely to avoid making methods calling `pin` mutating, which would be an API break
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
        // Safe to escape: `paths` keeps the FilePath (and its underlying
        // [SystemChar] buffer) alive until clear() or class deinit.
        return paths.last!.withPlatformString { $0 }
    }

    @usableFromInline
    func clear() {
        paths.removeAll(keepingCapacity: true)
    }
}

        @usableFromInline
        internal final class RegisteredLists {
            @usableFromInline var files: [UInt32] = []
            @usableFromInline var buffers: [iovec] = []
}

///IORing provides facilities for
/// * Registering and unregistering resources (files and buffers), an `io_uring` specific variation on Unix file IOdescriptors that improves their efficiency
/// * Registering and unregistering eventfds, which allow asynchronous waiting for completions
/// * Enqueueing IO requests
/// * Dequeueing IO completions
public struct IORing: ~Copyable {
            @usableFromInline let _engine: IORingEngine

            @usableFromInline let _registered: RegisteredLists

    @usableFromInline let _pendingPathBuffers: PendingPathBuffers

    var features = Features(rawValue: 0)
    
    /// RegisteredResource is used via its typealiases, RegisteredFile and RegisteredBuffer. Registering file descriptors and buffers with the IORing allows for more efficient access to them.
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

    /// SetupFlags represents configuration options to an IORing as it's being created
    public struct SetupFlags: OptionSet, RawRepresentable, Hashable {
        public var rawValue: UInt32

        @inlinable public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }
        @inlinable public static var pollCompletions: SetupFlags { .init(rawValue: UInt32(1) << 0) } //IORING_SETUP_IOPOLL
        @inlinable public static var pollSubmissions: SetupFlags { .init(rawValue: UInt32(1) << 1) } //IORING_SETUP_SQPOLL
        //TODO: figure out how to expose IORING_SETUP_SQ_AFF, IORING_SETUP_CQSIZE, IORING_SETUP_ATTACH_WQ
        @inlinable public static var clampMaxEntries: SetupFlags { .init(rawValue: UInt32(1) << 4) } //IORING_SETUP_CLAMP
        @inlinable public static var startDisabled: SetupFlags { .init(rawValue: UInt32(1) << 6) } //IORING_SETUP_R_DISABLED
        @inlinable public static var continueSubmittingOnError: SetupFlags { .init(rawValue: UInt32(1) << 7) } //IORING_SETUP_SUBMIT_ALL
        //TODO: do we want to expose IORING_SETUP_COOP_TASKRUN and IORING_SETUP_TASKRUN_FLAG?
        //public static var runTasksCooperatively: SetupFlags { .init(rawValue: UInt32(1) << 8) } //IORING_SETUP_COOP_TASKRUN
        //TODO: can we even do different size sqe/cqe? It requires a kernel feature, but how do we convince swift to let the types be different sizes?
        //internal static var use128ByteSQEs: SetupFlags { .init(rawValue: UInt32(1) << 10) } //IORING_SETUP_SQE128
        //internal static var use32ByteCQEs: SetupFlags { .init(rawValue: UInt32(1) << 11) } //IORING_SETUP_CQE32
        @inlinable public static var singleSubmissionThread: SetupFlags { .init(rawValue: UInt32(1) << 12) } //IORING_SETUP_SINGLE_ISSUER
        @inlinable public static var deferRunningTasks: SetupFlags { .init(rawValue: UInt32(1) << 13) } //IORING_SETUP_DEFER_TASKRUN
        //pretty sure we don't want to expose IORING_SETUP_NO_MMAP or IORING_SETUP_REGISTERED_FD_ONLY currently
        //TODO: should IORING_SETUP_NO_SQARRAY be the default? do we need to adapt anything to it?
    }

    /// Initializes an IORing with enough space for `queueDepth` prepared requests and completed operations
    public init(queueDepth: UInt32, flags: SetupFlags = []) throws(Errno) {
                let engine = try IORingEngine(queueDepth: queueDepth, flags: flags)
                self.features = engine.features
                self._registered = RegisteredLists()
                self._pendingPathBuffers = PendingPathBuffers(reservedCapacity: engine.freeCount)
                self._engine = engine
    }

    @inlinable
    internal func _blockingConsumeCompletionGuts<Err: Error>(
        minimumCount: UInt32,
        maximumCount: UInt32,
                timeout: Duration? = nil,
        consumer: (consuming IORing.Completion?, Errno?, Bool) throws(Err) -> Void
    ) throws(Err) {
        var count = 0
                while let completion = tryConsumeCompletion() {
            count += 1
            // We still return the completion for a failed operation so that the
            // caller can tell which request failed through its `context`.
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
            (completion: consuming Completion?, error, done) throws(Errno) in
            if let completion {
                result = consume completion
            } else if let error {
                throw error
            }
        }
        return result.take()!
    }

    /// Synchronously waits for an operation to complete for up to `timeout` (or forever if not specified)
    ///
    /// The completion is returned even if its operation failed. Check
    /// ``IORing/Completion/error`` to find out whether it did, and
    /// ``IORing/Completion/context`` to find out which request it belongs to.
    ///
    /// - Throws: An error of the ring itself, such as ``Errno/timeout`` when
    ///   no operation completed within `timeout`.
    @inlinable
    public func blockingConsumeCompletion(
        timeout: Duration? = nil
    ) throws(Errno) -> Completion {
                try _blockingConsumeOneCompletion(timeout: timeout)
    }

    /// Synchronously waits for `minimumCount` or more operations to complete for up to `timeout`
    /// (or forever if not specified). For each completed operation found, `consumer` is called to handle
    /// processing it.
    ///
    /// `consumer` receives a completion, an error, and whether consuming is done:
    /// - For each completed operation, it receives the completion. If the
    ///   operation failed, it receives the operation's error alongside the
    ///   completion.
    /// - If the ring itself fails, such as with ``Errno/timeout``, it receives
    ///   the error without a completion.
    /// - Once consuming is done, it is called a final time with `done` set to `true`.
    @inlinable
    public func blockingConsumeCompletions<Err: Error>(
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

    /// Takes a completed operation from the ring and returns it, if one is ready. Otherwise, returns nil.
    @inlinable
    public func tryConsumeCompletion() -> Completion? {
                guard let raw = _engine.take() else { return nil }
                return Completion(rawValue: raw)
    }

    /// Registers an event monitoring file descriptor with the ring. The file descriptor becomes readable whenever completions are ready to be dequeued. See `man eventfd(2)` for additional information.
    public mutating func registerEventFD(_ descriptor: FileDescriptor) throws(Errno) {
                try _engine.register(eventDescriptor: descriptor)
    }

    /// Removes a registered event file descriptor from the ring
    public mutating func unregisterEventFD() throws(Errno) {
                try _engine.unregisterEventDescriptor()
    }

    /// Registers `count` files with the ring for later use in IO operations
    ///
    /// - Throws: ``Errno/notSupported`` if the kernel can't open files into
    ///   slots, which requires Linux 5.15.
    public mutating func registerFileSlots(count: Int) throws(Errno) -> RegisteredResources<RegisteredFile.Resource> {
                precondition(_registered.files.isEmpty)
        precondition(count < UInt32.max)
        // Slots need `file_index` (Linux 5.15), which has no feature flag.
        // IORING_OP_LINKAT arrived in the same release.
        guard try _supportsOperation(SWIFT_IORING_OP_LINKAT) else {
            throw Errno.notSupported
        }
                try _engine.register(emptyFiles: count)
                _registered.files = [UInt32](repeating: UInt32.max, count: count)
        return registeredFileSlots
    }

    /// Returns `false` before Linux 5.6, which can't probe.
    internal func _supportsOperation(_ operation: swift_io_uring_op) throws(Errno) -> Bool {
                try _engine.supports(operation)
    }

    /// Removes registered files from the ring
            public func unregisterFiles() throws(Errno) {
                try _engine.unregisterFiles()
                _registered.files = []
    }

    /// Allows access to registered files by index
    @inlinable
    public var registeredFileSlots: RegisteredResources<RegisteredFile.Resource> {
                RegisteredResources(resources: _registered.files)
    }

    /// Registers buffers with the ring for later use in IO operations
    public mutating func registerBuffers(_ buffers: some Collection<UnsafeMutableRawBufferPointer>) throws(Errno)
        -> RegisteredResources<RegisteredBuffer.Resource>
    {
        precondition(buffers.count < UInt32.max)
                precondition(_registered.buffers.isEmpty)
                try _engine.register(buffers: buffers)
                _registered.buffers = buffers.map { $0.to_iovec() }
        return registeredBuffers
    }

    /// Registers buffers with the ring for later use in IO operations
    @inlinable
    public mutating func registerBuffers(_ buffers: UnsafeMutableRawBufferPointer...) throws(Errno)
        -> RegisteredResources<RegisteredBuffer.Resource>
    {
        try registerBuffers(buffers)
    }

    /// A view of the registered files or buffers in a ring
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

    /// Allows access to registered files by index
    @inlinable
    public var registeredBuffers: RegisteredResources<RegisteredBuffer.Resource> {
                RegisteredResources(resources: _registered.buffers)
    }

            public func unregisterBuffers() throws(Errno) {
                try _engine.unregisterBuffers()
                _registered.buffers = []
    }

    /// Sends all prepared requests to the kernel for processing. Results will be delivered as completions, which can be dequeued from the ring.
    @inlinable
    public func submitPreparedRequests() throws(Errno) {
                try _engine.submit()
        // IORING_FEAT_SUBMIT_STABLE guarantees the kernel has copied any
        // SQE-referenced data (e.g. openat/unlinkAt pathnames) before
        // io_uring_enter returns; safe to release path storage now.
        _pendingPathBuffers.clear()
    }

    /// Sends all prepared requests to the kernel for processing, and then dequeues at least `minimumCount` completions, waiting up to `timeout` for them to become available. `consumer` is called to process each completed IO operation as it becomes available.
    ///
    /// `consumer` receives a completion, an error, and whether consuming is done:
    /// - For each completed operation, it receives the completion. If the
    ///   operation failed, it receives the operation's error alongside the
    ///   completion.
    /// - If submitting the requests or waiting for completions fails, such as
    ///   with ``Errno/timeout``, it receives the error without a completion.
    /// - Once consuming is done, it is called a final time with `done` set to `true`.
    @inlinable
    public func submitPreparedRequestsAndConsumeCompletions<Err: Error>(
        minimumCount: UInt32 = 1,
        timeout: Duration? = nil,
        consumer: (consuming Completion?, Errno?, Bool) throws(Err) -> Void
    ) throws(Err) {
        //TODO: optimize this to one uring_enter
        do {
            try submitPreparedRequests()
        } catch (let e) {
            try consumer(nil, e, true)
        }
        try blockingConsumeCompletions(
            minimumCount: minimumCount,
            timeout: timeout,
            consumer: consumer
        )
    }

    /// Attempts to prepare an IO request for submission to the kernel. Returns false if no space is available to enqueue the request
    @inlinable
    public mutating func prepare(request: __owned Request) -> Bool {
                guard _engine.freeCount >= 1 else {
            return false
        }
                _engine.push(request.makeRawRequest(pathBuffers: _pendingPathBuffers))
                return true
    }

    /// Attempts to prepare a chain of linked IO requests for submission to the kernel. Returns false if not enough space is available to enqueue the request. If any linked operation fails, subsequent operations will be canceled. Linked operations always execute in order.
    @inlinable
    mutating func prepare(linkedRequests: some BidirectionalCollection<Request>) -> Bool {
        guard linkedRequests.count > 0 else {
            return true
        }
                guard _engine.freeCount >= linkedRequests.count else {
            return false
        }
        let last = linkedRequests.last!
        for req in linkedRequests.dropLast() {
            var raw = req.makeRawRequest(pathBuffers: _pendingPathBuffers)
            raw.linkToNextRequest()
                    _engine.push(raw)
        }
                _engine.push(last.makeRawRequest(pathBuffers: _pendingPathBuffers))
                return true
    }

    /// Prepares a sequence of requests for submission to the ring. Returns false if the submission queue doesn't have enough available space.
    @inlinable 
    public mutating func prepare(linkedRequests: Request...) -> Bool {
        prepare(linkedRequests: linkedRequests)
    }

    /// Prepares and submits a sequence of requests to the ring. Returns false if the submission queue doesn't have enough available space.
    @inlinable
    public mutating func submit(linkedRequests: Request...) throws(Errno) -> Bool {
        if !prepare(linkedRequests: linkedRequests) {
            return false
        }
        try submitPreparedRequests()
        return true
    }

    /// Describes which `io_uring` features are supported by the kernel this program is running on
    public struct Features: OptionSet, RawRepresentable, Hashable {
		public let rawValue: UInt32
		
		@inlinable public init(rawValue: UInt32) {
            self.rawValue = rawValue
        }
		
		//IORING_FEAT_SINGLE_MMAP is handled internally
		@inlinable public static var nonDroppingCompletions: Features { .init(rawValue: UInt32(1) << 1) } //IORING_FEAT_NODROP
		@inlinable public static var stableSubmissions: Features { .init(rawValue: UInt32(1) << 2) } //IORING_FEAT_SUBMIT_STABLE
		@inlinable public static var currentFilePosition: Features { .init(rawValue: UInt32(1) << 3) } //IORING_FEAT_RW_CUR_POS
		@inlinable public static var assumingTaskCredentials: Features { .init(rawValue: UInt32(1) << 4) } //IORING_FEAT_CUR_PERSONALITY
		@inlinable public static var fastPolling: Features { .init(rawValue: UInt32(1) << 5) } //IORING_FEAT_FAST_POLL
		@inlinable public static var epoll32BitFlags: Features { .init(rawValue: UInt32(1) << 6) } //IORING_FEAT_POLL_32BITS
		@inlinable public static var pollNonFixedFiles: Features { .init(rawValue: UInt32(1) << 7) } //IORING_FEAT_SQPOLL_NONFIXED
		@inlinable public static var extendedArguments: Features { .init(rawValue: UInt32(1) << 8) } //IORING_FEAT_EXT_ARG
		@inlinable public static var nativeWorkers: Features { .init(rawValue: UInt32(1) << 9) } //IORING_FEAT_NATIVE_WORKERS
		@inlinable public static var resourceTags: Features { .init(rawValue: UInt32(1) << 10) } //IORING_FEAT_RSRC_TAGS
		@inlinable public static var allowsSkippingSuccessfulCompletions: Features { .init(rawValue: UInt32(1) << 11) } //IORING_FEAT_CQE_SKIP
		@inlinable public static var improvedLinkedFiles: Features { .init(rawValue: UInt32(1) << 12) } //IORING_FEAT_LINKED_FILE
		@inlinable public static var registerRegisteredRings: Features { .init(rawValue: UInt32(1) << 13) } //IORING_FEAT_REG_REG_RING
		@inlinable public static var minimumTimeout: Features { .init(rawValue: UInt32(1) << 15) } //IORING_FEAT_MIN_TIMEOUT
		@inlinable public static var bundledSendReceive: Features { .init(rawValue: UInt32(1) << 14) } //IORING_FEAT_RECVSEND_BUNDLE
	}

    /// Describes which `io_uring` features are supported by the kernel this program is running on
	public var supportedFeatures: Features {
        return features
    }
}

extension IORing.RegisteredBuffer {
    @unsafe @inlinable public var unsafeBuffer: UnsafeMutableRawBufferPointer {
        return .init(start: resource.iov_base, count: resource.iov_len)
    }

    @inlinable public var mutableBytes: MutableRawSpan {
        @_lifetime(&self)
        mutating get {
            let span = MutableRawSpan(_unsafeBytes: unsafeBuffer)
            return unsafe _overrideLifetime(span, mutating: &self)
        }
    }

    @inlinable public var bytes: RawSpan {
        let span = RawSpan(_unsafeBytes: UnsafeRawBufferPointer(unsafeBuffer))
        return unsafe _overrideLifetime(span, borrowing: self)
    }
}
#endif // os(Linux)
#endif // compiler(>=6.2) && $Lifetimes
