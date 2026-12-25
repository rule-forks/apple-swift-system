// This source file is part of the Swift System open source project
//
// Copyright (c) 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

#if !os(Windows)

    #if SYSTEM_PACKAGE_DARWIN
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #elseif canImport(WASILibc)
        internal import CSystem
        import WASILibc
    #elseif canImport(Android)
        import Android
    #else
        #error("Unsupported Platform")
    #endif

    internal func _getTemporaryDirectory() throws -> FilePath {
        guard let tmp = unsafe system_getenv("TMPDIR") else {
            return "/tmp"
        }

        return unsafe FilePath(SystemString(platformString: tmp))
    }

    internal func _recursiveRemove(
        at path: FilePath
    ) throws {
        let dirfd = try FileDescriptor.open(path, .readOnly, options: .directory)
        defer {
            try? dirfd.close()
        }

        let dot: (CInterop.PlatformChar, CInterop.PlatformChar) = (46, 0)
        try withUnsafeBytes(of: dot) { bytes in
            guard let name = unsafe bytes.assumingMemoryBound(to: CInterop.PlatformChar.self).baseAddress else {
                preconditionFailure("the name of the directory has bytes")
            }
            unsafe try recursiveRemove(in: CInt(dirfd), name: name)
        }

        unsafe try path.withPlatformString {
            if unsafe system_rmdir($0) != 0 {
                throw Errno.current
            }
        }
    }

    private func impl_opendirat(
        _ dirfd: CInt,
        _ name: UnsafePointer<CInterop.PlatformChar>
    ) -> system_DIRPtr? {
        let fd = unsafe system_openat(
            dirfd,
            name,
            FileDescriptor.AccessMode.readOnly.rawValue
                | FileDescriptor.OpenOptions.directory.rawValue
        )
        if fd < 0 {
            return nil
        }
        return unsafe system_fdopendir(fd)
    }

    private func forEachFile(
        in dirfd: CInt,
        subdir: UnsafePointer<CInterop.PlatformChar>,
        _ body: (system_dirent) throws -> Void
    ) throws {
        guard let dir = unsafe impl_opendirat(dirfd, subdir) else {
            throw Errno.current
        }
        defer {
            _ = unsafe system_closedir(dir)
        }

        while let dirent = unsafe system_readdir(dir) {
            if unsafe dirent.pointee.d_name.0 == 46
                && (dirent.pointee.d_name.1 == 0
                    || (dirent.pointee.d_name.1 == 46
                        && dirent.pointee.d_name.2 == 0))
            {
                continue
            }

            unsafe try body(dirent.pointee)
        }
    }

    private func recursiveRemove(
        in dirfd: CInt,
        name: UnsafePointer<CInterop.PlatformChar>
    ) throws {
        unsafe try forEachFile(in: dirfd, subdir: name) { dirent in
            if dirent.d_type == SYSTEM_DT_DIR {
                try withUnsafeBytes(of: dirent.d_name) { bytes in
                    guard let name = unsafe bytes.assumingMemoryBound(to: CInterop.PlatformChar.self).baseAddress else {
                        preconditionFailure("a directory entry name has bytes")
                    }
                    unsafe try recursiveRemove(in: dirfd, name: name)
                }
            }
        }

        unsafe try forEachFile(in: dirfd, subdir: name) { dirent in
            let flag: CInt

            if dirent.d_type == SYSTEM_DT_DIR {
                flag = SYSTEM_AT_REMOVE_DIR
            } else {
                flag = 0
            }

            let result = withUnsafeBytes(of: dirent.d_name) { bytes in
                guard let name = unsafe bytes.assumingMemoryBound(to: CInterop.PlatformChar.self).baseAddress else {
                    preconditionFailure("a directory entry name has bytes")
                }
                return unsafe system_unlinkat(
                    dirfd,
                    name,
                    flag
                )
            }

            if result != 0 {
                throw Errno.current
            }
        }
    }

#endif
