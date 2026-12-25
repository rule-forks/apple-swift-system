// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift System open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

#if !os(Windows)

    #if SYSTEM_PACKAGE_DARWIN
        public import Darwin
    #elseif canImport(Glibc)
        public import Glibc
    #elseif canImport(Musl)
        public import Musl
    #elseif canImport(WASILibc)
        public import WASILibc
    #elseif canImport(Android)
        public import Android
    #else
        #error("Unsupported Platform")
    #endif

    @frozen
    @available(System 1.7.0, *)
    public struct Stat: RawRepresentable, Sendable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.Stat

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.Stat) { self.rawValue = rawValue }

        @frozen
        public struct Flags: OptionSet, Sendable, Hashable, Codable {

            @_alwaysEmitIntoClient
            public let rawValue: CInt

            @_alwaysEmitIntoClient
            public init(rawValue: CInt) { self.rawValue = rawValue }

            @_alwaysEmitIntoClient
            public static var symlinkNoFollow: Flags { Flags(rawValue: _AT_SYMLINK_NOFOLLOW) }

            #if SYSTEM_PACKAGE_DARWIN
                @_alwaysEmitIntoClient
                public static var symlinkNoFollowAny: Flags { Flags(rawValue: _AT_SYMLINK_NOFOLLOW_ANY) }
            #endif

            #if canImport(Darwin, _version: 346) || os(FreeBSD)
                @_alwaysEmitIntoClient
                public static var resolveBeneath: Flags { Flags(rawValue: _AT_RESOLVE_BENEATH) }
            #endif
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: FilePath,
            followTargetSymlink: Bool = true,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try path.withPlatformString {
                unsafe Self._stat(
                    $0,
                    followTargetSymlink: followTargetSymlink,
                    retryOnInterrupt: retryOnInterrupt
                )
            }.get()
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: UnsafePointer<CChar>,
            followTargetSymlink: Bool = true,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try Self._stat(
                path,
                followTargetSymlink: followTargetSymlink,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _stat(
            _ ptr: UnsafePointer<CChar>,
            followTargetSymlink: Bool,
            retryOnInterrupt: Bool
        ) -> Result<CInterop.Stat, Errno> {
            var result = CInterop.Stat()
            return nothingOrErrno(retryOnInterrupt: retryOnInterrupt) {
                if followTargetSymlink {
                    unsafe system_stat(ptr, &result)
                } else {
                    unsafe system_lstat(ptr, &result)
                }
            }.map { result }
        }

        @_alwaysEmitIntoClient
        public init(
            _ fd: FileDescriptor,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = try Self._fstat(
                fd,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _fstat(
            _ fd: FileDescriptor,
            retryOnInterrupt: Bool
        ) -> Result<CInterop.Stat, Errno> {
            var result = CInterop.Stat()
            return nothingOrErrno(retryOnInterrupt: retryOnInterrupt) {
                system_fstat(CInt(fd), &result)
            }.map { result }
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: FilePath,
            flags: Stat.Flags,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try path.withPlatformString {
                unsafe Self._fstatat(
                    $0,
                    relativeTo: _AT_FDCWD,
                    flags: flags,
                    retryOnInterrupt: retryOnInterrupt
                )
            }.get()
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: FilePath,
            relativeTo fd: FileDescriptor,
            flags: Stat.Flags,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try path.withPlatformString {
                unsafe Self._fstatat(
                    $0,
                    relativeTo: CInt(fd),
                    flags: flags,
                    retryOnInterrupt: retryOnInterrupt
                )
            }.get()
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: UnsafePointer<CChar>,
            flags: Stat.Flags,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try Self._fstatat(
                path,
                relativeTo: _AT_FDCWD,
                flags: flags,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @_alwaysEmitIntoClient
        public init(
            _ path: UnsafePointer<CChar>,
            relativeTo fd: FileDescriptor,
            flags: Stat.Flags,
            retryOnInterrupt: Bool = true
        ) throws(Errno) {
            self.rawValue = unsafe try Self._fstatat(
                path,
                relativeTo: CInt(fd),
                flags: flags,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _fstatat(
            _ path: UnsafePointer<CChar>,
            relativeTo fd: FileDescriptor.RawValue,
            flags: Stat.Flags,
            retryOnInterrupt: Bool
        ) -> Result<CInterop.Stat, Errno> {
            var result = CInterop.Stat()
            return nothingOrErrno(retryOnInterrupt: retryOnInterrupt) {
                unsafe system_fstatat(fd, path, &result, CInt(flags))
            }.map { result }
        }

        @_alwaysEmitIntoClient
        public var deviceID: DeviceID {
            get { DeviceID(rawValue: numericCast(rawValue.st_dev)) }
            set { rawValue.st_dev = numericCast(CInterop.DeviceID(newValue)) }
        }

        @_alwaysEmitIntoClient
        public var inode: Inode {
            get { Inode(rawValue: numericCast(rawValue.st_ino)) }
            set { rawValue.st_ino = numericCast(CInterop.Inode(newValue)) }
        }

        @_alwaysEmitIntoClient
        public var mode: FileMode {
            get { FileMode(rawValue: numericCast(rawValue.st_mode)) }
            set { rawValue.st_mode = numericCast(CInterop.Mode(newValue)) }
        }

        @_alwaysEmitIntoClient
        public var type: FileType {
            get { mode.type }
            set {
                var newMode = mode
                newMode.type = newValue
                mode = newMode
            }
        }

        @_alwaysEmitIntoClient
        public var permissions: FilePermissions {
            get { mode.permissions }
            set {
                var newMode = mode
                newMode.permissions = newValue
                mode = newMode
            }
        }

        @_alwaysEmitIntoClient
        public var linkCount: Int {
            get { Int(rawValue.st_nlink) }
            set { rawValue.st_nlink = numericCast(newValue) }
        }

        @_alwaysEmitIntoClient
        public var userID: UserID {
            get { UserID(rawValue: rawValue.st_uid) }
            set { rawValue.st_uid = CInterop.UserID(newValue) }
        }

        @_alwaysEmitIntoClient
        public var groupID: GroupID {
            get { GroupID(rawValue: rawValue.st_gid) }
            set { rawValue.st_gid = CInterop.GroupID(newValue) }
        }

        @_alwaysEmitIntoClient
        public var specialDeviceID: DeviceID {
            get { DeviceID(rawValue: numericCast(rawValue.st_rdev)) }
            set { rawValue.st_rdev = numericCast(CInterop.DeviceID(newValue)) }
        }

        @_alwaysEmitIntoClient
        public var size: Int64 {
            get { Int64(rawValue.st_size) }
            set { rawValue.st_size = numericCast(newValue) }
        }

        @_alwaysEmitIntoClient
        public var preferredIOBlockSize: Int {
            get { Int(rawValue.st_blksize) }
            set { rawValue.st_blksize = numericCast(newValue) }
        }

        @_alwaysEmitIntoClient
        public var blocksAllocated: Int64 {
            get { Int64(rawValue.st_blocks) }
            set { rawValue.st_blocks = numericCast(newValue) }
        }

        @_alwaysEmitIntoClient
        public var sizeAllocated: Int64 {
            512 * blocksAllocated
        }

        @_alwaysEmitIntoClient
        public var st_atim: timespec {
            get {
                #if SYSTEM_PACKAGE_DARWIN
                    rawValue.st_atimespec
                #else
                    rawValue.st_atim
                #endif
            }
            set {
                #if SYSTEM_PACKAGE_DARWIN
                    rawValue.st_atimespec = newValue
                #else
                    rawValue.st_atim = newValue
                #endif
            }
        }

        @_alwaysEmitIntoClient
        public var st_mtim: timespec {
            get {
                #if SYSTEM_PACKAGE_DARWIN
                    rawValue.st_mtimespec
                #else
                    rawValue.st_mtim
                #endif
            }
            set {
                #if SYSTEM_PACKAGE_DARWIN
                    rawValue.st_mtimespec = newValue
                #else
                    rawValue.st_mtim = newValue
                #endif
            }
        }

        @_alwaysEmitIntoClient
        public var st_ctim: timespec {
            get {
                #if SYSTEM_PACKAGE_DARWIN
                    rawValue.st_ctimespec
                #else
                    rawValue.st_ctim
                #endif
            }
            set {
                #if SYSTEM_PACKAGE_DARWIN
                    rawValue.st_ctimespec = newValue
                #else
                    rawValue.st_ctim = newValue
                #endif
            }
        }

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
            @_alwaysEmitIntoClient
            public var st_birthtim: timespec {
                get {
                    #if SYSTEM_PACKAGE_DARWIN
                        rawValue.st_birthtimespec
                    #else
                        rawValue.st_birthtim
                    #endif
                }
                set {
                    #if SYSTEM_PACKAGE_DARWIN
                        rawValue.st_birthtimespec = newValue
                    #else
                        rawValue.st_birthtim = newValue
                    #endif
                }
            }
        #endif

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
            @_alwaysEmitIntoClient
            public var flags: FileFlags {
                get { FileFlags(rawValue: rawValue.st_flags) }
                set { rawValue.st_flags = CInterop.FileFlags(newValue) }
            }

            @_alwaysEmitIntoClient
            public var generationNumber: UInt64 {
                get { UInt64(rawValue.st_gen) }
                set { rawValue.st_gen = numericCast(newValue) }
            }
        #endif
    }

    @available(System 1.7.0, *)
    extension Stat: Equatable {
        public static func == (lhs: Self, rhs: Self) -> Bool {
            guard lhs.rawValue.st_dev == rhs.rawValue.st_dev,
                lhs.rawValue.st_ino == rhs.rawValue.st_ino,
                lhs.rawValue.st_mode == rhs.rawValue.st_mode,
                lhs.rawValue.st_nlink == rhs.rawValue.st_nlink,
                lhs.rawValue.st_uid == rhs.rawValue.st_uid,
                lhs.rawValue.st_gid == rhs.rawValue.st_gid,
                lhs.rawValue.st_rdev == rhs.rawValue.st_rdev,
                lhs.rawValue.st_size == rhs.rawValue.st_size,
                lhs.rawValue.st_blksize == rhs.rawValue.st_blksize,
                lhs.rawValue.st_blocks == rhs.rawValue.st_blocks,
                lhs.st_atim.tv_sec == rhs.st_atim.tv_sec,
                lhs.st_atim.tv_nsec == rhs.st_atim.tv_nsec,
                lhs.st_mtim.tv_sec == rhs.st_mtim.tv_sec,
                lhs.st_mtim.tv_nsec == rhs.st_mtim.tv_nsec,
                lhs.st_ctim.tv_sec == rhs.st_ctim.tv_sec,
                lhs.st_ctim.tv_nsec == rhs.st_ctim.tv_nsec
            else {
                return false
            }
            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
                guard lhs.st_birthtim.tv_sec == rhs.st_birthtim.tv_sec,
                    lhs.st_birthtim.tv_nsec == rhs.st_birthtim.tv_nsec
                else {
                    return false
                }
            #endif
            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                guard lhs.rawValue.st_flags == rhs.rawValue.st_flags,
                    lhs.rawValue.st_gen == rhs.rawValue.st_gen
                else {
                    return false
                }
            #endif
            return true
        }
    }

    @available(System 1.7.0, *)
    extension Stat: Hashable {
        public func hash(into hasher: inout Hasher) {
            hasher.combine(rawValue.st_dev)
            hasher.combine(rawValue.st_ino)
            hasher.combine(rawValue.st_mode)
            hasher.combine(rawValue.st_nlink)
            hasher.combine(rawValue.st_uid)
            hasher.combine(rawValue.st_gid)
            hasher.combine(rawValue.st_rdev)
            hasher.combine(rawValue.st_size)
            hasher.combine(rawValue.st_blksize)
            hasher.combine(rawValue.st_blocks)
            hasher.combine(st_atim.tv_sec)
            hasher.combine(st_atim.tv_nsec)
            hasher.combine(st_mtim.tv_sec)
            hasher.combine(st_mtim.tv_nsec)
            hasher.combine(st_ctim.tv_sec)
            hasher.combine(st_ctim.tv_nsec)
            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
                hasher.combine(st_birthtim.tv_sec)
                hasher.combine(st_birthtim.tv_nsec)
            #endif
            #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
                hasher.combine(rawValue.st_flags)
                hasher.combine(rawValue.st_gen)
            #endif
        }
    }

    @available(System 1.7.0, *)
    extension FileDescriptor {

        @_alwaysEmitIntoClient
        public func stat(
            retryOnInterrupt: Bool = true
        ) throws(Errno) -> Stat {
            try Stat(self, retryOnInterrupt: retryOnInterrupt)
        }
    }

    @available(System 1.7.0, *)
    extension FilePath {

        @_alwaysEmitIntoClient
        public func stat(
            followTargetSymlink: Bool = true,
            retryOnInterrupt: Bool = true
        ) throws(Errno) -> Stat {
            try Stat(self, followTargetSymlink: followTargetSymlink, retryOnInterrupt: retryOnInterrupt)
        }

        @_alwaysEmitIntoClient
        public func stat(
            flags: Stat.Flags,
            retryOnInterrupt: Bool = true
        ) throws(Errno) -> Stat {
            try Stat(self, flags: flags, retryOnInterrupt: retryOnInterrupt)
        }

        @_alwaysEmitIntoClient
        public func stat(
            relativeTo fd: FileDescriptor,
            flags: Stat.Flags,
            retryOnInterrupt: Bool = true
        ) throws(Errno) -> Stat {
            try Stat(self, relativeTo: fd, flags: flags, retryOnInterrupt: retryOnInterrupt)
        }
    }

#endif

#if !os(Windows)
    @available(System 1.7.0, *)
    extension CInt {
        @inlinable internal init(_ brand: Stat.Flags) { self = brand.rawValue }
    }
#endif
