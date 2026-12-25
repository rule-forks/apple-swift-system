// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift System open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

#if os(Windows)

    @available(Windows, unavailable, message: "Consider using a Win32 API such as GetVolumeInformationW or GetDiskFreeSpaceExW instead.")
    public struct StatFS {
        public init(
            _ path: FilePath,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            fatalError("StatFS is unavailable on Windows")
        }

        public init(
            _ path: UnsafePointer<CChar>,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            fatalError("StatFS is unavailable on Windows")
        }

        public init(
            _ fd: FileDescriptor,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            fatalError("StatFS is unavailable on Windows")
        }
    }

#elseif os(WASI)

    @available(*, unavailable, message: "wasi-libc doesn't implement statfs or statvfs.")
    public struct StatFS {
        public init(
            _ path: FilePath,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            fatalError("StatFS is unavailable on WASI")
        }

        public init(
            _ path: UnsafePointer<CChar>,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            fatalError("StatFS is unavailable on WASI")
        }

        public init(
            _ fd: FileDescriptor,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            fatalError("StatFS is unavailable on WASI")
        }
    }

#else

    #if SYSTEM_PACKAGE_DARWIN
        public import Darwin
    #elseif canImport(Glibc)
        #if os(Linux)
            public import CSystemStatFS
        #endif
        public import Glibc
    #elseif canImport(Musl)
        public import Musl
    #elseif canImport(Android)
        public import Android
    #else
        #error("Unsupported Platform")
    #endif

    @frozen
    @available(System 1.9.0, *)
    public struct FileSystemID: RawRepresentable, Sendable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.FileSystemID

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.FileSystemID) { self.rawValue = rawValue }

        @_alwaysEmitIntoClient
        public init(_ rawValue: CInterop.FileSystemID) { self.rawValue = rawValue }
    }

    @available(System 1.9.0, *)
    extension FileSystemID {
        @_alwaysEmitIntoClient
        internal var _words: (Int32, Int32) {
            #if os(Linux) || os(Android)
                rawValue.__val
            #else
                rawValue.val
            #endif
        }

        @_alwaysEmitIntoClient
        internal init(_words words: (Int32, Int32)) {
            #if os(Linux) || os(Android)
                self.init(rawValue: CInterop.FileSystemID(__val: words))
            #else
                self.init(rawValue: CInterop.FileSystemID(val: words))
            #endif
        }
    }

    @available(System 1.9.0, *)
    extension FileSystemID: Equatable {
        @_alwaysEmitIntoClient
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs._words.0 == rhs._words.0 && lhs._words.1 == rhs._words.1
        }
    }

    @available(System 1.9.0, *)
    extension FileSystemID: Hashable {
        @_alwaysEmitIntoClient
        public func hash(into hasher: inout Hasher) {
            hasher.combine(_words.0)
            hasher.combine(_words.1)
        }
    }

    @available(System 1.9.0, *)
    extension FileSystemID: Codable {
        @_alwaysEmitIntoClient
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            try container.encode(_words.0)
            try container.encode(_words.1)
        }

        @_alwaysEmitIntoClient
        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            let val0 = try container.decode(Int32.self)
            let val1 = try container.decode(Int32.self)
            self.init(_words: (val0, val1))
        }
    }

    @available(System 1.9.0, *)
    extension FileSystemID: CustomStringConvertible, CustomDebugStringConvertible {
        @inline(never)
        public var description: String {
            "FileSystemID(\(_words.0), \(_words.1))"
        }

        public var debugDescription: String { self.description }
    }

    #if os(Linux) || os(Android)

        @frozen
        @available(System 1.9.0, *)
        public struct FileSystemType: RawRepresentable, Sendable, Hashable, Codable {

            @_alwaysEmitIntoClient
            public var rawValue: UInt32

            @_alwaysEmitIntoClient
            public init(rawValue: UInt32) { self.rawValue = rawValue }

            @_alwaysEmitIntoClient
            public init(_ rawValue: UInt32) { self.rawValue = rawValue }
        }
    #endif

    #if SYSTEM_PACKAGE_DARWIN

        @frozen
        @available(System 1.9.0, *)
        public struct FileSystemSubtype: RawRepresentable, Sendable, Hashable, Codable {

            @_alwaysEmitIntoClient
            public var rawValue: UInt32

            @_alwaysEmitIntoClient
            public init(rawValue: UInt32) { self.rawValue = rawValue }

            @_alwaysEmitIntoClient
            public init(_ rawValue: UInt32) { self.rawValue = rawValue }
        }
    #endif

    #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)

        @frozen
        @available(System 1.9.0, *)
        public struct FileSystemTypeName: RawRepresentable, Sendable, Hashable, Codable, ExpressibleByStringLiteral {

            @_alwaysEmitIntoClient
            public var rawValue: String

            @_alwaysEmitIntoClient
            public init(rawValue: String) { self.rawValue = rawValue }

            @_alwaysEmitIntoClient
            public init(_ rawValue: String) { self.rawValue = rawValue }

            @_alwaysEmitIntoClient
            public init(stringLiteral value: String) { self.rawValue = value }

            #if SYSTEM_PACKAGE_DARWIN
                @_alwaysEmitIntoClient
                public static var apfs: FileSystemTypeName { FileSystemTypeName(rawValue: "apfs") }

                @_alwaysEmitIntoClient
                public static var hfs: FileSystemTypeName { FileSystemTypeName(rawValue: "hfs") }
            #endif
        }

        @available(System 1.9.0, *)
        extension FileSystemTypeName: CustomStringConvertible, CustomDebugStringConvertible {
            @inline(never)
            public var description: String { rawValue }

            public var debugDescription: String { description.debugDescription }
        }
    #endif

    #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
        @available(System 1.9.0, *)
        extension String {
            @usableFromInline
            internal init(_nullTerminatedBytes buffer: UnsafeRawBufferPointer) {
                let bytes = unsafe buffer.prefix { $0 != 0 }
                self = unsafe String(decoding: bytes, as: CInterop.PlatformUnicodeEncoding.self)
            }
        }

        @available(System 1.9.0, *)
        extension FilePath {
            @usableFromInline
            internal init(_nullTerminatedBytes buffer: UnsafeRawBufferPointer) {
                let chars = unsafe buffer.bindMemory(to: CInterop.PlatformChar.self)
                guard let base = chars.baseAddress else {
                    self = FilePath()
                    return
                }
                self =
                    if unsafe chars.firstIndex(of: 0) != nil {
                        unsafe FilePath(platformString: base)
                    } else {
                        withUnsafeTemporaryAllocation(
                            of: CInterop.PlatformChar.self,
                            capacity: chars.count + 1
                        ) { terminatedBuffer in
                            guard let terminated = terminatedBuffer.baseAddress else {
                                preconditionFailure("a capacity of at least one has a base address")
                            }
                            unsafe terminated.initialize(from: base, count: chars.count)
                            unsafe terminatedBuffer[chars.count] = 0
                            return unsafe FilePath(platformString: terminated)
                        }
                    }
            }
        }
    #endif

    @frozen
    @available(System 1.9.0, *)
    public struct StatFS: RawRepresentable, Sendable, Hashable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.StatFS

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.StatFS) { self.rawValue = rawValue }

        @_alwaysEmitIntoClient
        public init(
            _ path: FilePath,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try path.withPlatformString {
                unsafe Self._statfs($0, retryOnInterrupt: retryOnInterrupt)
            }.get()
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: UnsafePointer<CChar>,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try Self._statfs(
                path,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _statfs(
            _ path: UnsafePointer<CChar>,
            retryOnInterrupt: Bool
        ) -> Result<CInterop.StatFS, Errno> {
            var result = CInterop.StatFS()
            return nothingOrErrno(retryOnInterrupt: retryOnInterrupt) {
                unsafe system_statfs(path, &result)
            }.map { result }
        }

        @_alwaysEmitIntoClient
        public init(
            _ fd: FileDescriptor,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = try Self._fstatfs(
                fd,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _fstatfs(
            _ fd: FileDescriptor,
            retryOnInterrupt: Bool
        ) -> Result<CInterop.StatFS, Errno> {
            var result = CInterop.StatFS()
            return nothingOrErrno(retryOnInterrupt: retryOnInterrupt) {
                system_fstatfs(CInt(fd), &result)
            }.map { result }
        }

        @_alwaysEmitIntoClient
        public var blockSize: Int {
            get { Int(clamping: rawValue.f_bsize) }
            set { rawValue.f_bsize = .init(clamping: newValue) }
        }

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
            @_alwaysEmitIntoClient
            public var preferredIOBlockSize: Int {
                get { Int(clamping: rawValue.f_iosize) }
                set { rawValue.f_iosize = .init(clamping: newValue) }
            }
        #else
            @_alwaysEmitIntoClient
            public var fragmentSize: Int {
                get { Int(clamping: rawValue.f_frsize) }
                set { rawValue.f_frsize = .init(clamping: newValue) }
            }
        #endif

        @_alwaysEmitIntoClient
        internal var _fundamentalBlockSize: UInt64 {
            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                UInt64(clamping: rawValue.f_bsize)
            #else
                UInt64(clamping: rawValue.f_frsize)
            #endif
        }

        @_alwaysEmitIntoClient
        internal func _saturatingSpace(_ blocks: UInt64) -> UInt64 {
            let (result, overflow) = blocks.multipliedReportingOverflow(by: _fundamentalBlockSize)
            return overflow ? .max : result
        }

        @_alwaysEmitIntoClient
        public var totalBlocks: UInt64 {
            get { UInt64(clamping: rawValue.f_blocks) }
            set { rawValue.f_blocks = .init(clamping: newValue) }
        }

        @_alwaysEmitIntoClient
        public var totalSpace: UInt64 { _saturatingSpace(totalBlocks) }

        @_alwaysEmitIntoClient
        public var freeBlocks: UInt64 {
            get { UInt64(clamping: rawValue.f_bfree) }
            set { rawValue.f_bfree = .init(clamping: newValue) }
        }

        @_alwaysEmitIntoClient
        public var freeSpace: UInt64 { _saturatingSpace(freeBlocks) }

        @_alwaysEmitIntoClient
        public var availableBlocks: UInt64 {
            get { UInt64(clamping: rawValue.f_bavail) }
            set { rawValue.f_bavail = .init(clamping: newValue) }
        }

        @_alwaysEmitIntoClient
        public var availableSpace: UInt64 { _saturatingSpace(availableBlocks) }

        @_alwaysEmitIntoClient
        public var totalInodes: UInt64 {
            get { UInt64(clamping: rawValue.f_files) }
            set { rawValue.f_files = .init(clamping: newValue) }
        }

        @_alwaysEmitIntoClient
        public var freeInodes: UInt64 {
            get { UInt64(clamping: rawValue.f_ffree) }
            set { rawValue.f_ffree = .init(clamping: newValue) }
        }

        #if os(OpenBSD)
            @_alwaysEmitIntoClient
            public var availableInodes: UInt64 {
                get { UInt64(clamping: rawValue.f_favail) }
                set { rawValue.f_favail = .init(clamping: newValue) }
            }
        #endif

        #if !SYSTEM_PACKAGE_DARWIN
            @_alwaysEmitIntoClient
            public var maximumNameLength: Int {
                get {
                    #if os(Linux) || os(Android)
                        Int(clamping: rawValue.f_namelen)
                    #else
                        Int(clamping: rawValue.f_namemax)
                    #endif
                }
                set {
                    #if os(Linux) || os(Android)
                        rawValue.f_namelen = .init(clamping: newValue)
                    #else
                        rawValue.f_namemax = .init(clamping: newValue)
                    #endif
                }
            }
        #endif

        @_alwaysEmitIntoClient
        public var fileSystemID: FileSystemID {
            get { FileSystemID(rawValue: rawValue.f_fsid) }
            set { rawValue.f_fsid = CInterop.FileSystemID(newValue) }
        }

        @_alwaysEmitIntoClient
        public var mountFlags: MountFlags {
            get {
                #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                    MountFlags(rawValue: rawValue.f_flags)
                #elseif os(Linux) || os(Android)
                    MountFlags(rawValue: CInterop.MountFlags(truncatingIfNeeded: rawValue.f_flags) & ~_ST_VALID_BIT)
                #endif
            }
            set {
                #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                    rawValue.f_flags = CInterop.MountFlags(newValue)
                #elseif os(Linux) || os(Android)
                    let valid = CInterop.MountFlags(truncatingIfNeeded: rawValue.f_flags) & _ST_VALID_BIT
                    rawValue.f_flags = .init(truncatingIfNeeded: CInterop.MountFlags(newValue) | valid)
                #endif
            }
        }

        #if os(Linux) || os(Android)
            @_alwaysEmitIntoClient
            public var type: FileSystemType {
                get {
                    FileSystemType(rawValue: UInt32(truncatingIfNeeded: rawValue.f_type))
                }
                set {
                    rawValue.f_type = .init(truncatingIfNeeded: UInt32(newValue))
                }
            }
        #endif

        #if SYSTEM_PACKAGE_DARWIN
            @_alwaysEmitIntoClient
            public var subtype: FileSystemSubtype {
                get { FileSystemSubtype(rawValue: rawValue.f_fssubtype) }
                set { rawValue.f_fssubtype = UInt32(newValue) }
            }
        #endif

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
            @_alwaysEmitIntoClient
            public var owner: UserID {
                get { UserID(rawValue: rawValue.f_owner) }
                set { rawValue.f_owner = CInterop.UserID(newValue) }
            }

            @_alwaysEmitIntoClient
            public var typeName: FileSystemTypeName {
                FileSystemTypeName(
                    rawValue: withUnsafeBytes(of: rawValue.f_fstypename) {
                        unsafe String(_nullTerminatedBytes: $0)
                    }
                )
            }

            @_alwaysEmitIntoClient
            public var mountPoint: FilePath {
                withUnsafeBytes(of: rawValue.f_mntonname) {
                    unsafe FilePath(_nullTerminatedBytes: $0)
                }
            }

            @_alwaysEmitIntoClient
            public var mountSource: FilePath {
                withUnsafeBytes(of: rawValue.f_mntfromname) {
                    unsafe FilePath(_nullTerminatedBytes: $0)
                }
            }
        #endif
    }

    @available(System 1.9.0, *)
    extension StatFS {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            guard lhs.rawValue.f_bsize == rhs.rawValue.f_bsize,
                lhs.rawValue.f_blocks == rhs.rawValue.f_blocks,
                lhs.rawValue.f_bfree == rhs.rawValue.f_bfree,
                lhs.rawValue.f_bavail == rhs.rawValue.f_bavail,
                lhs.rawValue.f_files == rhs.rawValue.f_files,
                lhs.rawValue.f_ffree == rhs.rawValue.f_ffree,
                lhs.fileSystemID == rhs.fileSystemID
            else {
                return false
            }

            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                guard lhs.rawValue.f_iosize == rhs.rawValue.f_iosize,
                    lhs.rawValue.f_flags == rhs.rawValue.f_flags,
                    lhs.rawValue.f_owner == rhs.rawValue.f_owner,
                    _nullTerminatedBytesEqual(
                        lhs.rawValue.f_fstypename,
                        rhs.rawValue.f_fstypename
                    ),
                    _nullTerminatedBytesEqual(
                        lhs.rawValue.f_mntonname,
                        rhs.rawValue.f_mntonname
                    ),
                    _nullTerminatedBytesEqual(
                        lhs.rawValue.f_mntfromname,
                        rhs.rawValue.f_mntfromname
                    )
                else {
                    return false
                }
            #elseif os(Linux) || os(Android)
                guard lhs.rawValue.f_type == rhs.rawValue.f_type,
                    lhs.rawValue.f_frsize == rhs.rawValue.f_frsize,
                    lhs.rawValue.f_flags == rhs.rawValue.f_flags,
                    lhs.rawValue.f_namelen == rhs.rawValue.f_namelen
                else {
                    return false
                }
            #endif

            #if SYSTEM_PACKAGE_DARWIN
                guard lhs.rawValue.f_type == rhs.rawValue.f_type,
                    lhs.rawValue.f_fssubtype == rhs.rawValue.f_fssubtype,
                    lhs.rawValue.f_flags_ext == rhs.rawValue.f_flags_ext
                else {
                    return false
                }
            #elseif os(FreeBSD)
                guard lhs.rawValue.f_version == rhs.rawValue.f_version,
                    lhs.rawValue.f_type == rhs.rawValue.f_type,
                    lhs.rawValue.f_namemax == rhs.rawValue.f_namemax,
                    lhs.rawValue.f_syncwrites == rhs.rawValue.f_syncwrites,
                    lhs.rawValue.f_asyncwrites == rhs.rawValue.f_asyncwrites,
                    lhs.rawValue.f_syncreads == rhs.rawValue.f_syncreads,
                    lhs.rawValue.f_asyncreads == rhs.rawValue.f_asyncreads
                else {
                    return false
                }
            #elseif os(OpenBSD)
                guard lhs.rawValue.f_favail == rhs.rawValue.f_favail,
                    lhs.rawValue.f_namemax == rhs.rawValue.f_namemax,
                    lhs.rawValue.f_syncwrites == rhs.rawValue.f_syncwrites,
                    lhs.rawValue.f_syncreads == rhs.rawValue.f_syncreads,
                    lhs.rawValue.f_asyncwrites == rhs.rawValue.f_asyncwrites,
                    lhs.rawValue.f_asyncreads == rhs.rawValue.f_asyncreads,
                    lhs.rawValue.f_ctime == rhs.rawValue.f_ctime,
                    _nullTerminatedBytesEqual(
                        lhs.rawValue.f_mntfromspec,
                        rhs.rawValue.f_mntfromspec
                    )
                else {
                    return false
                }
            #endif

            return true
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(rawValue.f_bsize)
            hasher.combine(rawValue.f_blocks)
            hasher.combine(rawValue.f_bfree)
            hasher.combine(rawValue.f_bavail)
            hasher.combine(rawValue.f_files)
            hasher.combine(rawValue.f_ffree)
            hasher.combine(fileSystemID)

            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                hasher.combine(rawValue.f_iosize)
                hasher.combine(rawValue.f_flags)
                hasher.combine(rawValue.f_owner)
                Self._combineNullTerminatedBytes(rawValue.f_fstypename, into: &hasher)
                Self._combineNullTerminatedBytes(rawValue.f_mntonname, into: &hasher)
                Self._combineNullTerminatedBytes(rawValue.f_mntfromname, into: &hasher)
            #elseif os(Linux) || os(Android)
                hasher.combine(rawValue.f_type)
                hasher.combine(rawValue.f_frsize)
                hasher.combine(rawValue.f_flags)
                hasher.combine(rawValue.f_namelen)
            #endif

            #if SYSTEM_PACKAGE_DARWIN
                hasher.combine(rawValue.f_type)
                hasher.combine(rawValue.f_fssubtype)
                hasher.combine(rawValue.f_flags_ext)
            #elseif os(FreeBSD)
                hasher.combine(rawValue.f_version)
                hasher.combine(rawValue.f_type)
                hasher.combine(rawValue.f_namemax)
                hasher.combine(rawValue.f_syncwrites)
                hasher.combine(rawValue.f_asyncwrites)
                hasher.combine(rawValue.f_syncreads)
                hasher.combine(rawValue.f_asyncreads)
            #elseif os(OpenBSD)
                hasher.combine(rawValue.f_favail)
                hasher.combine(rawValue.f_namemax)
                hasher.combine(rawValue.f_syncwrites)
                hasher.combine(rawValue.f_syncreads)
                hasher.combine(rawValue.f_asyncwrites)
                hasher.combine(rawValue.f_asyncreads)
                hasher.combine(rawValue.f_ctime)
                Self._combineNullTerminatedBytes(rawValue.f_mntfromspec, into: &hasher)
            #endif
        }

        @inline(__always)
        private static func _nullTerminatedBytesEqual<T>(_ lhs: T, _ rhs: T) -> Bool {
            withUnsafeBytes(of: lhs) { lhsBytes in
                withUnsafeBytes(of: rhs) { rhsBytes in
                    unsafe lhsBytes.prefix { $0 != 0 }.elementsEqual(unsafe rhsBytes.prefix { $0 != 0 })
                }
            }
        }

        @inline(__always)
        private static func _combineNullTerminatedBytes<T>(
            _ value: T,
            into hasher: inout Hasher
        ) {
            withUnsafeBytes(of: value) { buffer in
                let bytes = unsafe buffer.prefix { $0 != 0 }
                unsafe hasher.combine(bytes.count)
                unsafe hasher.combine(bytes: .init(rebasing: bytes))
            }
        }
    }

#endif

#if !os(Windows) && !os(WASI)
    @available(System 1.9.0, *)
    extension CInterop.FileSystemID {
        @inlinable internal init(_ brand: FileSystemID) { self = brand.rawValue }
    }
#endif

#if os(Linux) || os(Android)
    @available(System 1.9.0, *)
    extension UInt32 {
        @inlinable internal init(_ brand: FileSystemType) { self = brand.rawValue }
    }
#endif

#if SYSTEM_PACKAGE_DARWIN
    @available(System 1.9.0, *)
    extension UInt32 {
        @inlinable internal init(_ brand: FileSystemSubtype) { self = brand.rawValue }
    }
#endif
