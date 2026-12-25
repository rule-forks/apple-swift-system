#if compiler(>=6.2) && $Lifetimes
    #if os(Linux)

        @_spi(Syscall) internal import Kernel
        @_spi(Syscall) internal import Kernel_Completion
        public import CSystemIOUring
        #if canImport(Glibc)
            import Glibc
        #elseif canImport(Musl)
            import Musl
        #endif

        private typealias Uring = Kernel.IO.Uring

        @usableFromInline
        internal final class IORingEngine {
            @exclusivity(unchecked) private var ring: Uring
            private let entries: Int
            internal let features: IORing.Features

            internal init(queueDepth: UInt32, flags: IORing.SetupFlags) throws(Errno) {
                var params = Uring.Params(flags: Uring.Setup.Options(flags))
                let descriptor: ISO.`9945`.Kernel.Descriptor
                do throws(Uring.Error) {
                    descriptor = try Uring.setup(entries: .init(_unchecked: Cardinal(UInt(queueDepth))), params: &params)
                } catch {
                    throw Errno(error)
                }
                guard params.features.contains(.noDrop), params.features.contains(.submitStable) else {
                    throw Errno.invalidArgument
                }
                entries = Int(bitPattern: params.sqEntries)
                features = IORing.Features(params.features)
                do throws(Uring.Error) {
                    unsafe ring = try Uring(descriptor: descriptor, params: params)
                } catch {
                    throw Errno(error)
                }
            }
        }

        extension IORingEngine {
            @usableFromInline
            internal var freeCount: Int {
                let unconsumed = unsafe Int(bitPattern: ring.unconsumed)
                let pending = unsafe Int(bitPattern: ring.pending)
                return entries - unconsumed - pending
            }

            @usableFromInline
            internal func push(_ request: consuming RawIORequest) {
                unsafe ring.next.entry = Uring.Submission.Queue.Entry(request)
                unsafe ring.advance()
            }

            @usableFromInline
            internal func submit() throws(Errno) {
                _ = unsafe ring.flush()
                repeat {
                    do throws(Uring.Error) {
                        _ = unsafe try ring.enter(toSubmit: ring.unconsumed, minComplete: .zero, flags: [])
                    } catch {
                        let code = error.code.posix
                        if code != EINTR && code != EAGAIN {
                            throw Errno(error)
                        }
                    }
                } while unsafe ring.unconsumed != .zero
            }
        }

        extension IORingEngine {
            @usableFromInline
            internal func wait(count: UInt32, timeout: Duration?) -> Bool {
                let minimum = Uring.Completion.Count(_unchecked: Cardinal(UInt(count)))
                while true {
                    do throws(Uring.Error) {
                        if let timeout {
                            _ = unsafe try ring.enter(toSubmit: .zero, minComplete: minimum, timeout: timeout, flags: [])
                        } else {
                            _ = unsafe try ring.enter(toSubmit: .zero, minComplete: minimum, flags: .getEvents)
                        }
                        return true
                    } catch {
                        let code = error.code.posix
                        if code == EBUSY { return true }
                        if code == ETIME { return false }
                        if code != EINTR && code != EAGAIN {
                            // swift-linter:disable:next fatal error outside tests
                            // REASON: The original stops the program here, and the method's type has no error for it.
                            fatalError("fatal error in receiving requests: " + Errno(error).debugDescription)
                        }
                    }
                }
            }

            @usableFromInline
            internal func take() -> swift_io_uring_cqe? {
                guard let entry = unsafe ring.take() else { return nil }
                return swift_io_uring_cqe(entry)
            }
        }

        extension IORingEngine {
            internal func register(eventDescriptor: FileDescriptor) throws(Errno) {
                try retrying { () throws(Uring.Error) in
                    try eventDescriptor.lent { descriptor throws(Uring.Error) in
                        unsafe try ring.register(eventfd: descriptor)
                    }
                }
            }

            internal func unregisterEventDescriptor() throws(Errno) {
                try retrying { () throws(Uring.Error) in unsafe try ring.unregisterEventfd() }
            }

            internal func register(emptyFiles count: Int) throws(Errno) {
                let slots = [Int32](repeating: -1, count: count)
                try retrying { () throws(Uring.Error) in unsafe try ring.register(files: slots.span) }
            }

            internal func unregisterFiles() throws(Errno) {
                try retrying { () throws(Uring.Error) in unsafe try ring.unregisterFiles() }
            }

            internal func register(buffers: some Swift.Collection<UnsafeMutableRawBufferPointer>) throws(Errno) {
                let segments = unsafe buffers.map { unsafe ISO.`9945`.Kernel.IO.Vector.Segment($0) }
                try segments.withUnsafeBufferPointer { pointer throws(Errno) in
                    try retrying { () throws(Uring.Error) in unsafe try ring.register(buffers: pointer) }
                }
            }

            internal func unregisterBuffers() throws(Errno) {
                try retrying { () throws(Uring.Error) in unsafe try ring.unregisterBuffers() }
            }

            internal func supports(_ operation: swift_io_uring_op) throws(Errno) -> Bool {
                guard let opcode = Uring.Opcode(operation) else { return false }
                var supported = false
                try retrying { () throws(Uring.Error) in supported = unsafe try ring.supports(opcode) }
                return supported
            }

            private func retrying(_ call: () throws(Uring.Error) -> Void) throws(Errno) {
                while true {
                    do throws(Uring.Error) {
                        return try call()
                    } catch {
                        if error.code.posix != EINTR { throw Errno(error) }
                    }
                }
            }
        }

        extension Errno {
            fileprivate init(_ error: Uring.Error) {
                self.init(rawValue: error.code.posix ?? Errno.ioError.rawValue)
            }
        }

        extension FileDescriptor {
            fileprivate func lent<Failure: Swift::Error>(
                _ body: (borrowing ISO.`9945`.Kernel.Descriptor) throws(Failure) -> Void
            ) throws(Failure) {
                try lending(rawValue, body)
            }
        }

        extension IORing.Features {
            fileprivate init(_ features: Uring.Params.Features) {
                self.init(rawValue: features.rawValue)
            }
        }

        extension Uring.Setup.Options {
            fileprivate init(_ flags: IORing.SetupFlags) {
                self.init(rawValue: flags.rawValue)
            }
        }

        extension Uring.Opcode {
            fileprivate init?(_ operation: swift_io_uring_op) {
                guard let number = UInt8(exactly: operation.rawValue) else { return nil }
                self.init(rawValue: number)
            }
        }

        extension Uring.Submission.Queue.Entry {
            fileprivate init(_ request: consuming RawIORequest) {
                unsafe self.init(bytes: unsafeBitCast(request.rawValue, to: InlineArray<64, UInt8>.self))
            }
        }

        extension swift_io_uring_cqe {
            fileprivate init(_ entry: Kernel.IO.Uring.Completion.Queue.Entry) {
                self.init()
                user_data = entry.data.underlying
                res = entry.result
                flags = entry.flags.rawValue
            }
        }
    #endif
#endif
