// This source file is part of the Swift System open source project
//
// Copyright (c) 2023 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

#if compiler(>=6.2) && $Lifetimes
    #if os(Linux)

        public import CSystemIOUring
        #if canImport(Glibc)
            public import Glibc
        #elseif canImport(Musl)
            public import Musl
        #endif

        @usableFromInline
        internal struct RawIORequest: ~Copyable {
            @usableFromInline var rawValue: swift_io_uring_sqe

            @inlinable public init() {
                self.rawValue = swift_io_uring_sqe()
            }
        }

        extension RawIORequest {
            @usableFromInline
            enum Operation: UInt8 {
                case nop = 0
                case readv = 1
                case writev = 2
                case fsync = 3
                case readFixed = 4
                case writeFixed = 5
                case pollAdd = 6
                case pollRemove = 7
                case syncFileRange = 8
                case sendMessage = 9
                case receiveMessage = 10
                case asyncCancel = 14
                case link_timeout = 15
                case openAt = 18
                case close = 19
                case filesUpdate = 20
                case statx = 21
                case read = 22
                case write = 23
                case openAt2 = 28
                case unlinkAt = 36
            }

            public struct Flags: OptionSet, Hashable, Codable {
                public let rawValue: UInt8

                @inlinable public init(rawValue: UInt8) {
                    self.rawValue = rawValue
                }

                @inlinable public static var fixedFile: RawIORequest.Flags { Flags(rawValue: 1 << 0) }
                @inlinable public static var drainQueue: RawIORequest.Flags { Flags(rawValue: 1 << 1) }
                @inlinable public static var linkRequest: RawIORequest.Flags { Flags(rawValue: 1 << 2) }
                @inlinable public static var hardlinkRequest: RawIORequest.Flags { Flags(rawValue: 1 << 3) }
                @inlinable public static var asynchronous: RawIORequest.Flags { Flags(rawValue: 1 << 4) }
                @inlinable public static var selectBuffer: RawIORequest.Flags { Flags(rawValue: 1 << 5) }
                @inlinable public static var skipSuccess: RawIORequest.Flags { Flags(rawValue: 1 << 6) }
            }

            @inlinable var operation: Operation {
                get {
                    guard let operation = Operation(rawValue: rawValue.opcode) else { preconditionFailure("an unknown operation code") }
                    return operation
                }
                set { rawValue.opcode = UInt8(newValue) }
            }

            @inlinable var userData: UInt64 {
                get { rawValue.user_data }
                set { rawValue.user_data = newValue }
            }

            @inlinable var fixedFileSlot: Int32 {
                get { rawValue.fd }
                set { rawValue.fd = newValue }
            }

            @inlinable var bufferIndex: UInt16 {
                get { rawValue.buf_index }
                set { rawValue.buf_index = newValue }
            }

            @inlinable var openFlags: UInt32 {
                get { rawValue.open_flags }
                set { rawValue.open_flags = newValue }
            }

            @inlinable var length: UInt32 {
                get { rawValue.len }
                set { rawValue.len = newValue }
            }

            @inlinable var timeoutFlags: UInt32 {
                get { rawValue.timeout_flags }
                set { rawValue.timeout_flags = newValue }
            }

            @inlinable var cancel_flags: UInt32 {
                get { rawValue.cancel_flags }
                set { rawValue.cancel_flags = newValue }
            }

            @inlinable var addr: UInt64 {
                get { rawValue.addr }
                set { rawValue.addr = newValue }
            }

            @_alwaysEmitIntoClient var pollEvents: IORing.Request.PollEvents {
                get { .init(rawValue: Self._applyPollMask(rawValue.poll32_events)) }
                set { rawValue.poll32_events = Self._applyPollMask(UInt32(newValue)) }
            }

            @_alwaysEmitIntoClient static func _applyPollMask(_ mask: UInt32) -> UInt32 {
                #if _endian(big)
                    return (mask &<< 16) | (mask &>> 16)
                #else
                    return mask
                #endif
            }

            @inlinable public var flags: Flags {
                get { Flags(rawValue: rawValue.flags) }
                set { rawValue.flags = UInt8(newValue) }
            }

            @inlinable public mutating func linkToNextRequest() {
                flags.insert(.linkRequest)
            }

            @inlinable public var fileDescriptor: FileDescriptor {
                get { FileDescriptor(rawValue: rawValue.fd) }
                set { rawValue.fd = CInt(newValue) }
            }

            @inlinable public var offset: UInt64? {
                get {
                    guard rawValue.off != UInt64.max else { return nil }
                    return rawValue.off
                }
                set {
                    if let val = newValue {
                        rawValue.off = val
                    } else {
                        rawValue.off = UInt64.max
                    }
                }
            }

            @inlinable var buffer: UnsafeMutableRawBufferPointer {
                get {
                    guard let address = UInt(exactly: rawValue.addr) else { preconditionFailure("the address does not fit a UInt") }
                    let ptr = unsafe UnsafeMutableRawPointer(bitPattern: address)
                    return unsafe UnsafeMutableRawBufferPointer(start: ptr, count: Int(rawValue.len))
                }

                set {
                    guard let base = newValue.baseAddress, let count = UInt32(exactly: newValue.count) else {
                        preconditionFailure("a buffer has a base address and at most UInt32.max bytes")
                    }
                    rawValue.addr = UInt64(Int(bitPattern: base))
                    rawValue.len = count
                }
            }

            public enum RequestFlags {
                case readWriteFlags(ReadWriteFlags)
                case timeoutFlags(TimeOutFlags)
                case openFlags(FileDescriptor.OpenOptions)
            }

            public struct ReadWriteFlags: OptionSet, Hashable, Codable {
                public var rawValue: UInt32
                @inlinable public init(rawValue: UInt32) {
                    self.rawValue = rawValue
                }

                @inlinable public static var highPriority: RawIORequest.ReadWriteFlags { ReadWriteFlags(rawValue: 1 << 0) }

                @inlinable public static var dataSync: RawIORequest.ReadWriteFlags { ReadWriteFlags(rawValue: 1 << 1) }

                @inlinable public static var fileSync: RawIORequest.ReadWriteFlags { ReadWriteFlags(rawValue: 1 << 2) }

                @inlinable public static var noWait: RawIORequest.ReadWriteFlags { ReadWriteFlags(rawValue: 1 << 3) }

                @inlinable public static var append: RawIORequest.ReadWriteFlags { ReadWriteFlags(rawValue: 1 << 4) }
            }

            public struct TimeOutFlags: OptionSet, Hashable, Codable {
                public var rawValue: UInt32

                @inlinable public init(rawValue: UInt32) {
                    self.rawValue = rawValue
                }

                @inlinable public static var relativeTime: RawIORequest.TimeOutFlags { TimeOutFlags(rawValue: 0) }
                @inlinable public static var absoluteTime: RawIORequest.TimeOutFlags { TimeOutFlags(rawValue: 1 << 0) }
            }
        }

        extension RawIORequest {
            @inlinable
            static func nop() -> RawIORequest {
                var req: RawIORequest = RawIORequest()
                req.operation = .nop
                return req
            }

            @inlinable
            static func withTimeoutRequest<R, E: Swift.Error>(
                linkedTo opEntry: UnsafeMutablePointer<swift_io_uring_sqe>,
                in timeoutEntry: UnsafeMutablePointer<swift_io_uring_sqe>,
                duration: Duration,
                flags: TimeOutFlags,
                work: () throws(E) -> R
            ) throws(E) -> R {

                unsafe opEntry.pointee.flags |= Flags.linkRequest.rawValue
                unsafe opEntry.pointee.off = 1
                var ts = timespec(
                    tv_sec: Int(duration.components.seconds),
                    tv_nsec: Int(duration.components.attoseconds / 1_000_000_000)
                )
                return try withUnsafePointer(to: &ts) { tsPtr throws(E) -> R in
                    var req: RawIORequest = RawIORequest()
                    req.operation = .link_timeout
                    req.timeoutFlags = UInt32(flags)
                    req.rawValue.len = 1
                    req.rawValue.addr = UInt64(UInt(bitPattern: tsPtr))
                    unsafe timeoutEntry.pointee = req.rawValue
                    return try work()
                }
            }
        }
    #endif
#endif

#if compiler(>=6.2) && $Lifetimes && os(Linux)
    extension UInt8 {
        @inlinable internal init(_ brand: RawIORequest.Operation) { self = brand.rawValue }
    }
#endif

#if compiler(>=6.2) && $Lifetimes && os(Linux)
    extension UInt8 {
        @inlinable internal init(_ brand: RawIORequest.Flags) { self = brand.rawValue }
    }
#endif

#if compiler(>=6.2) && $Lifetimes && os(Linux)
    extension UInt32 {
        @inlinable internal init(_ brand: RawIORequest.TimeOutFlags) { self = brand.rawValue }
    }
#endif
