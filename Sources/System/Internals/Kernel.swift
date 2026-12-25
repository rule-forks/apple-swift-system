#if SYSTEM_PACKAGE_DARWIN || (os(Linux) && !os(Android))

    @_spi(Syscall) internal import Kernel
    internal import String

    #if SYSTEM_PACKAGE_DARWIN
        import Darwin
    #elseif canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

    private typealias Calls = ISO.`9945`.Kernel

    private func fail<Result: FixedWidthInteger & SignedInteger>(_ code: Error::Error.Code) -> Result {
        errno = code.posix ?? EIO
        return -1
    }

    @inline(__always)
    func lending<Result, Failure: Swift::Error>(
        _ fd: CInt,
        _ body: (borrowing ISO.`9945`.Kernel.Descriptor) throws(Failure) -> Result
    ) throws(Failure) -> Result {
        let descriptor = Calls.Descriptor(_rawValue: fd)
        do throws(Failure) {
            let result = try body(descriptor)
            _ = descriptor.take()
            return result
        } catch {
            _ = descriptor.take()
            throw error
        }
    }

    internal func kernel_open(
        _ path: UnsafePointer<CChar>,
        _ oflag: CInt,
        _ mode: CInterop.Mode
    ) -> CInt {
        let access: Calls.File.Open.Mode
        switch oflag & O_ACCMODE {
        case O_RDONLY: access = .read
        case O_WRONLY: access = .write
        case O_RDWR: access = .readWrite
        default: return unsafe open(path, oflag, mode)
        }
        return unsafe path.withMemoryRebound(to: Path::Path.Char.self, capacity: strlen(path) + 1) { units in
            let view = unsafe Path::Path.Borrowed(units, count: Cardinal(UInt(strlen(path))))
            do throws(Calls.File.Open.Error) {
                return try Calls.File.Open.open(
                    path: view,
                    mode: access,
                    permissions: Calls.File.Permissions(rawValue: UInt16(truncatingIfNeeded: mode)),
                    options: Calls.File.Open.Options(rawValue: oflag & ~O_ACCMODE)
                ).take()
            } catch {
                return fail(error.code)
            }
        }
    }

    internal func kernel_close(_ fd: CInt) -> CInt {
        do throws(Calls.Close.Error) {
            try Calls.Close.close(Calls.Descriptor(_rawValue: fd))
            return 0
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_read(
        _ fd: CInt,
        _ buffer: UnsafeMutableRawBufferPointer
    ) -> Int {
        do throws(Calls.IO.Read.Error) {
            return try lending(fd) { descriptor throws(Calls.IO.Read.Error) in
                unsafe Int(bitPattern: try Calls.IO.Read.read(descriptor, into: buffer))
            }
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_pread(
        _ fd: CInt,
        _ buffer: UnsafeMutableRawBufferPointer,
        _ offset: off_t
    ) -> Int {
        do throws(Calls.IO.Read.Error) {
            return try lending(fd) { descriptor throws(Calls.IO.Read.Error) in
                unsafe Int(
                    bitPattern: try Calls.IO.Read.pread(
                        descriptor,
                        into: buffer,
                        at: Calls.File.Offset(Int64(offset))
                    )
                )
            }
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_write(
        _ fd: CInt,
        _ buffer: UnsafeRawBufferPointer
    ) -> Int {
        do throws(Calls.IO.Write.Error) {
            return try lending(fd) { descriptor throws(Calls.IO.Write.Error) in
                unsafe Int(bitPattern: try Calls.IO.Write.write(descriptor, from: buffer))
            }
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_pwrite(
        _ fd: CInt,
        _ buffer: UnsafeRawBufferPointer,
        _ offset: off_t
    ) -> Int {
        do throws(Calls.IO.Write.Error) {
            return try lending(fd) { descriptor throws(Calls.IO.Write.Error) in
                unsafe Int(
                    bitPattern: try Calls.IO.Write.pwrite(
                        descriptor,
                        from: buffer,
                        at: Calls.File.Offset(Int64(offset))
                    )
                )
            }
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_lseek(_ fd: CInt, _ offset: off_t, _ whence: CInt) -> off_t {
        do throws(Calls.File.Seek.Error) {
            return off_t(
                try Calls.File.Seek.seek(
                    fd: fd,
                    offset: Int64(offset),
                    whence: Calls.File.Seek.Whence(rawValue: whence)
                )
            )
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_dup(_ fd: CInt) -> CInt {
        do throws(Calls.Descriptor.Duplicate.Error) {
            return try lending(fd) { descriptor throws(Calls.Descriptor.Duplicate.Error) in
                try Calls.Descriptor.Duplicate.duplicate(descriptor).take()
            }
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_dup2(_ fd: CInt, _ target: CInt) -> CInt {
        do throws(Calls.Descriptor.Duplicate.Error) {
            try Calls.Descriptor.Duplicate.duplicate(fd: fd, toFd: target)
            return target
        } catch {
            return fail(error.code)
        }
    }

    internal func kernel_ftruncate(_ fd: CInt, _ length: off_t) -> CInt {
        do throws(Error::Error) {
            try Calls.File.Truncate.truncate(fd: fd, to: Calls.File.Size(Int64(length)))
            return 0
        } catch {
            return fail(error.code)
        }
    }

#endif
