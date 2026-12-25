// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed by rule-forks from the original: on Apple's platforms and Linux the calls go to rule.codes' kernel packages.

internal import CSystem

#if SYSTEM_PACKAGE_DARWIN
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#elseif canImport(Musl)
    import Musl
#elseif canImport(WASILibc)
    import WASILibc
#elseif os(Windows)
    import ucrt
#elseif canImport(Android)
    import Android
#else
    #error("Unsupported Platform")
#endif

internal func system_strerror_r(
    _ errnum: CInt,
    _ buffer: UnsafeMutablePointer<CChar>,
    _ length: Int
) -> CInt {
    unsafe csystem_strerror_r(errnum, buffer, length)
}

#if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
    private var emptyBuffer: UnsafeMutableRawPointer {
        unsafe UnsafeMutableRawPointer(bitPattern: 1).unsafelyUnwrapped
    }
#endif

internal func system_open(
    _ path: UnsafePointer<CInterop.PlatformChar>,
    _ oflag: Int32
) -> CInt {
    #if ENABLE_MOCKING
        if mockingEnabled {
            return unsafe _mock(path: path, oflag)
        }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return unsafe kernel_open(path, oflag, 0)
    #else
        return open(path, oflag)
    #endif
}

internal func system_open(
    _ path: UnsafePointer<CInterop.PlatformChar>,
    _ oflag: Int32,
    _ mode: CInterop.Mode
) -> CInt {
    #if ENABLE_MOCKING
        if mockingEnabled {
            return unsafe _mock(path: path, oflag, mode)
        }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return unsafe kernel_open(path, oflag, mode)
    #else
        return open(path, oflag, mode)
    #endif
}

internal func system_close(_ fd: Int32) -> Int32 {
    #if ENABLE_MOCKING
        if mockingEnabled { return _mock(fd) }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return kernel_close(fd)
    #else
        return close(fd)
    #endif
}

internal func system_read(
    _ fd: Int32,
    _ buf: UnsafeMutableRawPointer?,
    _ nbyte: Int
) -> Int {
    #if ENABLE_MOCKING
        if mockingEnabled { return unsafe _mockInt(fd, buf, nbyte) }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return unsafe kernel_read(fd, UnsafeMutableRawBufferPointer(start: buf ?? emptyBuffer, count: nbyte))
    #else
        return read(fd, buf, nbyte)
    #endif
}

internal func system_pread(
    _ fd: Int32,
    _ buf: UnsafeMutableRawPointer?,
    _ nbyte: Int,
    _ offset: off_t
) -> Int {
    #if ENABLE_MOCKING
        if mockingEnabled { return unsafe _mockInt(fd, buf, nbyte, offset) }
    #endif
    #if os(Android)
        var zero = UInt8.zero
        return withUnsafeMutablePointer(to: &zero) {
            pread(fd, buf ?? UnsafeMutableRawPointer($0), nbyte, offset)
        }
    #elseif SYSTEM_PACKAGE_DARWIN || os(Linux)
        return unsafe kernel_pread(
            fd,
            UnsafeMutableRawBufferPointer(start: buf ?? emptyBuffer, count: nbyte),
            offset
        )
    #else
        return pread(fd, buf, nbyte, offset)
    #endif
}

internal func system_lseek(
    _ fd: Int32,
    _ off: off_t,
    _ whence: Int32
) -> off_t {
    #if ENABLE_MOCKING
        if mockingEnabled { return _mockOffT(fd, off, whence) }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return kernel_lseek(fd, off, whence)
    #else
        return lseek(fd, off, whence)
    #endif
}

internal func system_write(
    _ fd: Int32,
    _ buf: UnsafeRawPointer?,
    _ nbyte: Int
) -> Int {
    #if ENABLE_MOCKING
        if mockingEnabled { return unsafe _mockInt(fd, buf, nbyte) }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return unsafe kernel_write(fd, UnsafeRawBufferPointer(start: buf ?? UnsafeRawPointer(emptyBuffer), count: nbyte))
    #else
        return write(fd, buf, nbyte)
    #endif
}

internal func system_pwrite(
    _ fd: Int32,
    _ buf: UnsafeRawPointer?,
    _ nbyte: Int,
    _ offset: off_t
) -> Int {
    #if ENABLE_MOCKING
        if mockingEnabled { return unsafe _mockInt(fd, buf, nbyte, offset) }
    #endif
    #if os(Android)
        var zero = UInt8.zero
        return withUnsafeMutablePointer(to: &zero) {
            pwrite(fd, buf ?? UnsafeRawPointer($0), nbyte, offset)
        }
    #elseif SYSTEM_PACKAGE_DARWIN || os(Linux)
        return unsafe kernel_pwrite(
            fd,
            UnsafeRawBufferPointer(start: buf ?? UnsafeRawPointer(emptyBuffer), count: nbyte),
            offset
        )
    #else
        return pwrite(fd, buf, nbyte, offset)
    #endif
}

#if !os(WASI)
    internal func system_dup(_ fd: Int32) -> Int32 {
        #if ENABLE_MOCKING
            if mockingEnabled { return _mock(fd) }
        #endif
        #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
            return kernel_dup(fd)
        #else
            return dup(fd)
        #endif
    }

    internal func system_dup2(_ fd: Int32, _ fd2: Int32) -> Int32 {
        #if ENABLE_MOCKING
            if mockingEnabled { return _mock(fd, fd2) }
        #endif
        #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
            return kernel_dup2(fd, fd2)
        #else
            return dup2(fd, fd2)
        #endif
    }

    @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
    internal func system_dup3(_ fd: Int32, _ fd2: Int32, _ oflag: Int32) -> Int32 {
        #if ENABLE_MOCKING
            if mockingEnabled { return _mock(fd, fd2, oflag) }
        #endif
        return csystem_posix_dup3(fd, fd2, oflag)
    }
#endif

#if !os(WASI)
    internal func system_pipe(_ fds: UnsafeMutablePointer<Int32>) -> CInt {
        #if ENABLE_MOCKING
            if mockingEnabled { return unsafe _mock(fds) }
        #endif
        return unsafe pipe(fds)
    }

    @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
    internal func system_pipe2(_ fds: UnsafeMutablePointer<Int32>, _ oflag: Int32) -> CInt {
        #if ENABLE_MOCKING
            if mockingEnabled { return unsafe _mock(fds, oflag) }
        #endif
        return unsafe csystem_posix_pipe2(fds, oflag)
    }
#endif

internal func system_ftruncate(_ fd: Int32, _ length: off_t) -> Int32 {
    #if ENABLE_MOCKING
        if mockingEnabled { return _mock(fd, length) }
    #endif
    #if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))
        return kernel_ftruncate(fd, length)
    #else
        return ftruncate(fd, length)
    #endif
}

internal func system_mkdir(
    _ path: UnsafePointer<CInterop.PlatformChar>,
    _ mode: CInterop.Mode
) -> CInt {
    #if ENABLE_MOCKING
        if mockingEnabled { return unsafe _mock(path: path, mode) }
    #endif
    return unsafe mkdir(path, mode)
}

internal func system_rmdir(
    _ path: UnsafePointer<CInterop.PlatformChar>
) -> CInt {
    #if ENABLE_MOCKING
        if mockingEnabled { return unsafe _mock(path: path) }
    #endif
    return unsafe rmdir(path)
}

#if SYSTEM_PACKAGE_DARWIN
    internal let SYSTEM_CS_DARWIN_USER_TEMP_DIR = _CS_DARWIN_USER_TEMP_DIR

    internal func system_confstr(
        _ name: CInt,
        _ buf: UnsafeMutablePointer<CInterop.PlatformChar>,
        _ len: Int
    ) -> Int {
        return unsafe confstr(name, buf, len)
    }
#endif

#if !os(Windows)
    internal let SYSTEM_AT_REMOVE_DIR = AT_REMOVEDIR
    #if os(WASI)
        internal let SYSTEM_DT_DIR = _getConst_DT_DIR()
        internal typealias system_dirent = _system_dirent
    #else
        internal let SYSTEM_DT_DIR = DT_DIR
        internal typealias system_dirent = dirent
    #endif
    #if os(Linux) || os(Android) || os(FreeBSD) || os(OpenBSD) || os(WASI)
        internal typealias system_DIRPtr = OpaquePointer
    #else
        internal typealias system_DIRPtr = UnsafeMutablePointer<DIR>
    #endif

    internal func system_unlinkat(
        _ fd: CInt,
        _ path: UnsafePointer<CInterop.PlatformChar>,
        _ flag: CInt
    ) -> CInt {
        #if ENABLE_MOCKING
            if mockingEnabled { return unsafe _mock(fd, path, flag) }
        #endif
        return unsafe unlinkat(fd, path, flag)
    }

    internal func system_fdopendir(
        _ fd: CInt
    ) -> system_DIRPtr? {
        return unsafe fdopendir(fd)
    }

    internal func system_readdir(
        _ dir: system_DIRPtr
    ) -> UnsafeMutablePointer<system_dirent>? {
        #if os(WASI)
            return _system_dirent_from_wasi_dirent(readdir(dir))
        #else
            return unsafe readdir(dir)
        #endif
    }

    internal func system_rewinddir(
        _ dir: system_DIRPtr
    ) {
        return unsafe rewinddir(dir)
    }

    internal func system_closedir(
        _ dir: system_DIRPtr
    ) -> CInt {
        return unsafe closedir(dir)
    }

    internal func system_openat(
        _ fd: CInt,
        _ path: UnsafePointer<CInterop.PlatformChar>,
        _ oflag: Int32
    ) -> CInt {
        #if ENABLE_MOCKING
            if mockingEnabled {
                return unsafe _mock(fd, path, oflag)
            }
        #endif
        return unsafe openat(fd, path, oflag)
    }
#endif

#if !os(WASI)
    internal func system_umask(
        _ mode: CInterop.Mode
    ) -> CInterop.Mode {
        return umask(mode)
    }
#endif

internal func system_getenv(
    _ name: UnsafePointer<CChar>
) -> UnsafeMutablePointer<CChar>? {
    return unsafe getenv(name)
}
