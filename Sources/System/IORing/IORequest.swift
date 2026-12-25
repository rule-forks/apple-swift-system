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

        @usableFromInline
        @safe internal enum IORequestCore {
            case nop(context: UInt64)
            case openat(
                atDirectory: FileDescriptor,
                path: FilePath,
                FileDescriptor.AccessMode,
                options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
                permissions: FilePermissions? = nil,
                context: UInt64 = 0
            )
            case openatSlot(
                atDirectory: FileDescriptor,
                path: FilePath,
                FileDescriptor.AccessMode,
                options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
                permissions: FilePermissions? = nil,
                intoSlot: IORing.RegisteredFile,
                context: UInt64 = 0
            )
            case pollAdd(
                file: FileDescriptor,
                events: IORing.Request.PollEvents,
                isMultiShot: Bool = false,
                context: UInt64 = 0
            )
            case read(
                file: FileDescriptor,
                buffer: IORing.RegisteredBuffer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case readUnregistered(
                file: FileDescriptor,
                buffer: UnsafeMutableRawBufferPointer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case readSlot(
                file: IORing.RegisteredFile,
                buffer: IORing.RegisteredBuffer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case readUnregisteredSlot(
                file: IORing.RegisteredFile,
                buffer: UnsafeMutableRawBufferPointer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case write(
                file: FileDescriptor,
                buffer: IORing.RegisteredBuffer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case writeUnregistered(
                file: FileDescriptor,
                buffer: UnsafeMutableRawBufferPointer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case writeSlot(
                file: IORing.RegisteredFile,
                buffer: IORing.RegisteredBuffer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case writeUnregisteredSlot(
                file: IORing.RegisteredFile,
                buffer: UnsafeMutableRawBufferPointer,
                offset: UInt64 = 0,
                context: UInt64 = 0
            )
            case close(
                FileDescriptor,
                context: UInt64 = 0
            )
            case closeSlot(
                IORing.RegisteredFile,
                context: UInt64 = 0
            )
            case unlinkAt(
                atDirectory: FileDescriptor,
                path: FilePath,
                context: UInt64 = 0
            )
            case cancel(
                flags: UInt32
            )
            case cancelContext(
                flags: UInt32,
                targetContext: UInt64
            )
            case cancelFD(
                flags: UInt32,
                targetFD: FileDescriptor
            )
            case cancelFDSlot(
                flags: UInt32,
                target: IORing.RegisteredFile
            )

        }

        @inline(__always) @inlinable
        internal func makeRawRequest_readWrite_registered(
            file: FileDescriptor,
            buffer: IORing.RegisteredBuffer,
            offset: UInt64,
            context: UInt64 = 0,
            request: consuming RawIORequest
        ) -> RawIORequest {
            request.fileDescriptor = file
            unsafe request.buffer = unsafe buffer.unsafeBuffer
            guard let bufferIndex = unsafe UInt16(exactly: buffer.index) else { preconditionFailure("the buffer index does not fit a UInt16") }
            request.bufferIndex = bufferIndex
            request.offset = offset
            request.userData = context
            return request
        }

        @inline(__always) @inlinable
        internal func makeRawRequest_readWrite_registered_slot(
            file: IORing.RegisteredFile,
            buffer: IORing.RegisteredBuffer,
            offset: UInt64,
            context: UInt64 = 0,
            request: consuming RawIORequest
        ) -> RawIORequest {
            guard let slot = Int32(exactly: file.index) else { preconditionFailure("the file slot does not fit an Int32") }
            request.fixedFileSlot = slot
            request.flags = .fixedFile
            unsafe request.buffer = unsafe buffer.unsafeBuffer
            guard let bufferIndex = unsafe UInt16(exactly: buffer.index) else { preconditionFailure("the buffer index does not fit a UInt16") }
            request.bufferIndex = bufferIndex
            request.offset = offset
            request.userData = context
            return request
        }

        @inline(__always) @inlinable
        internal func makeRawRequest_readWrite_unregistered(
            file: FileDescriptor,
            buffer: UnsafeMutableRawBufferPointer,
            offset: UInt64,
            context: UInt64 = 0,
            request: consuming RawIORequest
        ) -> RawIORequest {
            request.fileDescriptor = file
            unsafe request.buffer = unsafe buffer
            request.offset = offset
            request.userData = context
            return request
        }

        @inline(__always) @inlinable
        internal func makeRawRequest_readWrite_unregistered_slot(
            file: IORing.RegisteredFile,
            buffer: UnsafeMutableRawBufferPointer,
            offset: UInt64,
            context: UInt64 = 0,
            request: consuming RawIORequest
        ) -> RawIORequest {
            guard let slot = Int32(exactly: file.index) else { preconditionFailure("the file slot does not fit an Int32") }
            request.fixedFileSlot = slot
            request.flags = .fixedFile
            unsafe request.buffer = unsafe buffer
            request.offset = offset
            request.userData = context
            return request
        }

        extension IORing {
            public struct Request {
                @usableFromInline var core: IORequestCore

                @inlinable internal init(core inCore: IORequestCore) {
                    core = inCore
                }

                @inlinable internal consuming func extractCore() -> IORequestCore {
                    return core
                }
            }
        }

        extension IORing.Request {
            @inlinable public static func nop(context: UInt64 = 0) -> IORing.Request {
                .init(core: .nop(context: context))
            }

            @inlinable public static func pollAdd(
                _ file: FileDescriptor,
                events: PollEvents,
                isMultiShot: Bool = false,
                context: UInt64 = 0
            ) -> IORing.Request {
                .init(core: .pollAdd(file: file, events: events, isMultiShot: isMultiShot, context: context))
            }

            @inlinable public static func read(
                _ file: IORing.RegisteredFile,
                into buffer: IORing.RegisteredBuffer,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(core: .readSlot(file: file, buffer: buffer, offset: offset, context: context))
            }

            @inlinable public static func read(
                _ file: FileDescriptor,
                into buffer: IORing.RegisteredBuffer,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(core: .read(file: file, buffer: buffer, offset: offset, context: context))
            }

            @inlinable public static func read(
                _ file: IORing.RegisteredFile,
                into buffer: UnsafeMutableRawBufferPointer,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(core: .readUnregisteredSlot(file: file, buffer: buffer, offset: offset, context: context))
            }

            @inlinable public static func read(
                _ file: FileDescriptor,
                into buffer: UnsafeMutableRawBufferPointer,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(core: .readUnregistered(file: file, buffer: buffer, offset: offset, context: context))
            }

            @inlinable public static func write(
                _ buffer: IORing.RegisteredBuffer,
                into file: IORing.RegisteredFile,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(core: .writeSlot(file: file, buffer: buffer, offset: offset, context: context))
            }

            @inlinable public static func write(
                _ buffer: IORing.RegisteredBuffer,
                into file: FileDescriptor,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(core: .write(file: file, buffer: buffer, offset: offset, context: context))
            }

            @available(*, deprecated, message: "Use the overload accepting UnsafeRawBufferPointer instead.")
            @_disfavoredOverload
            @inlinable public static func write(
                _ buffer: UnsafeMutableRawBufferPointer,
                into file: IORing.RegisteredFile,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(
                    core: .writeUnregisteredSlot(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context
                    )
                )
            }

            @available(*, deprecated, message: "Use the overload accepting UnsafeRawBufferPointer instead.")
            @_disfavoredOverload
            @inlinable public static func write(
                _ buffer: UnsafeMutableRawBufferPointer,
                into file: FileDescriptor,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(
                    core: .writeUnregistered(file: file, buffer: buffer, offset: offset, context: context)
                )
            }

            @inlinable public static func write(
                _ buffer: UnsafeRawBufferPointer,
                into file: IORing.RegisteredFile,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(
                    core: .writeUnregisteredSlot(
                        file: file,
                        buffer: UnsafeMutableRawBufferPointer(mutating: buffer),
                        offset: offset,
                        context: context
                    )
                )
            }

            @inlinable public static func write(
                _ buffer: UnsafeRawBufferPointer,
                into file: FileDescriptor,
                at offset: UInt64 = 0,
                context: UInt64 = 0
            ) -> IORing.Request {
                unsafe .init(
                    core: .writeUnregistered(
                        file: file,
                        buffer: UnsafeMutableRawBufferPointer(mutating: buffer),
                        offset: offset,
                        context: context
                    )
                )
            }

            @inlinable public static func close(
                _ file: FileDescriptor,
                context: UInt64 = 0
            ) -> IORing.Request {
                .init(core: .close(file, context: context))
            }

            @inlinable public static func close(
                _ file: IORing.RegisteredFile,
                context: UInt64 = 0
            ) -> IORing.Request {
                .init(core: .closeSlot(file, context: context))
            }

            @inlinable public static func open(
                _ path: FilePath,
                in directory: FileDescriptor,
                into slot: IORing.RegisteredFile,
                mode: FileDescriptor.AccessMode,
                options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
                permissions: FilePermissions? = nil,
                context: UInt64 = 0
            ) -> IORing.Request {
                .init(
                    core: .openatSlot(
                        atDirectory: directory,
                        path: path,
                        mode,
                        options: options,
                        permissions: permissions,
                        intoSlot: slot,
                        context: context
                    )
                )
            }

            @inlinable public static func open(
                _ path: FilePath,
                in directory: FileDescriptor,
                mode: FileDescriptor.AccessMode,
                options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
                permissions: FilePermissions? = nil,
                context: UInt64 = 0
            ) -> IORing.Request {
                .init(
                    core: .openat(
                        atDirectory: directory,
                        path: path,
                        mode,
                        options: options,
                        permissions: permissions,
                        context: context
                    )
                )
            }

            @inlinable public static func unlink(
                _ path: FilePath,
                in directory: FileDescriptor,
                context: UInt64 = 0
            ) -> IORing.Request {
                .init(core: .unlinkAt(atDirectory: directory, path: path, context: context))
            }

            public enum CancellationMatch {
                case all
                case first
            }

            @inlinable public static func cancel(
                _ matchAll: CancellationMatch,
                matchingContext: UInt64
            ) -> IORing.Request {
                switch matchAll {
                case .all:
                    .init(core: .cancelContext(flags: SWIFT_IORING_ASYNC_CANCEL_ALL | SWIFT_IORING_ASYNC_CANCEL_USERDATA, targetContext: matchingContext))

                case .first:
                    .init(core: .cancelContext(flags: SWIFT_IORING_ASYNC_CANCEL_USERDATA, targetContext: matchingContext))
                }
            }

            @inlinable public static func cancel(
                _ matchAll: CancellationMatch,
                matching: FileDescriptor
            ) -> IORing.Request {
                switch matchAll {
                case .all:
                    .init(core: .cancelFD(flags: SWIFT_IORING_ASYNC_CANCEL_ALL | SWIFT_IORING_ASYNC_CANCEL_FD, targetFD: matching))

                case .first:
                    .init(core: .cancelFD(flags: SWIFT_IORING_ASYNC_CANCEL_FD, targetFD: matching))
                }
            }

            @inlinable public static func cancel(
                _ matchAll: CancellationMatch,
                matching: IORing.RegisteredFile
            ) -> IORing.Request {
                switch matchAll {
                case .all:
                    .init(core: .cancelFDSlot(flags: SWIFT_IORING_ASYNC_CANCEL_ALL | SWIFT_IORING_ASYNC_CANCEL_FD | SWIFT_IORING_ASYNC_CANCEL_FD_FIXED, target: matching))

                case .first:
                    .init(core: .cancelFDSlot(flags: SWIFT_IORING_ASYNC_CANCEL_FD | SWIFT_IORING_ASYNC_CANCEL_FD_FIXED, target: matching))
                }
            }

            @inlinable public static func cancel(
                _ matchAll: CancellationMatch,
            ) -> IORing.Request {
                switch matchAll {
                case .all:
                    .init(core: .cancel(flags: SWIFT_IORING_ASYNC_CANCEL_ALL | SWIFT_IORING_ASYNC_CANCEL_ANY))

                case .first:
                    .init(core: .cancel(flags: SWIFT_IORING_ASYNC_CANCEL_ANY))
                }
            }

            @inline(__always) @inlinable
            internal consuming func makeRawRequest(
                pathBuffers: PendingPathBuffers
            ) -> RawIORequest {
                var request = RawIORequest()
                switch extractCore() {
                case .nop(let context):
                    request.operation = .nop
                    request.userData = context

                case .openatSlot(
                    let atDirectory,
                    let path,
                    let mode,
                    let options,
                    let permissions,
                    let fileSlot,
                    let context
                ):
                    request.operation = .openAt
                    request.fileDescriptor = atDirectory
                    request.rawValue.addr = unsafe UInt64(
                        UInt(bitPattern: pathBuffers.pin(path))
                    )
                    request.openFlags = UInt32(bitPattern: CInt(options) | CInt(mode))
                    request.length = permissions.map { CModeT($0) } ?? 0
                    request.rawValue.file_index = UInt32(fileSlot.index + 1)
                    request.userData = context

                case .openat(
                    let atDirectory,
                    let path,
                    let mode,
                    let options,
                    let permissions,
                    let context
                ):
                    request.operation = .openAt
                    request.fileDescriptor = atDirectory
                    request.rawValue.addr = unsafe UInt64(
                        UInt(bitPattern: pathBuffers.pin(path))
                    )
                    request.openFlags = UInt32(bitPattern: CInt(options) | CInt(mode))
                    request.length = permissions.map { CModeT($0) } ?? 0
                    request.userData = context

                case .write(let file, let buffer, let offset, let context):
                    request.operation = .writeFixed
                    return unsafe makeRawRequest_readWrite_registered(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .writeSlot(let file, let buffer, let offset, let context):
                    request.operation = .writeFixed
                    return unsafe makeRawRequest_readWrite_registered_slot(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .writeUnregistered(let file, let buffer, let offset, let context):
                    request.operation = .write
                    return unsafe makeRawRequest_readWrite_unregistered(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .writeUnregisteredSlot(let file, let buffer, let offset, let context):
                    request.operation = .write
                    return unsafe makeRawRequest_readWrite_unregistered_slot(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .read(let file, let buffer, let offset, let context):
                    request.operation = .readFixed
                    return unsafe makeRawRequest_readWrite_registered(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .readSlot(let file, let buffer, let offset, let context):
                    request.operation = .readFixed
                    return unsafe makeRawRequest_readWrite_registered_slot(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .readUnregistered(let file, let buffer, let offset, let context):
                    request.operation = .read
                    return unsafe makeRawRequest_readWrite_unregistered(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .readUnregisteredSlot(let file, let buffer, let offset, let context):
                    request.operation = .read
                    return unsafe makeRawRequest_readWrite_unregistered_slot(
                        file: file,
                        buffer: buffer,
                        offset: offset,
                        context: context,
                        request: request
                    )

                case .close(let file, let context):
                    request.operation = .close
                    request.fileDescriptor = file
                    request.userData = context

                case .closeSlot(let file, let context):
                    request.operation = .close
                    request.rawValue.file_index = UInt32(file.index + 1)
                    request.userData = context

                case .unlinkAt(let atDirectory, let path, let context):
                    request.operation = .unlinkAt
                    request.fileDescriptor = atDirectory
                    request.rawValue.addr = unsafe UInt64(
                        UInt(bitPattern: pathBuffers.pin(path))
                    )
                    request.userData = context

                case .cancelContext(let flags, let targetContext):
                    request.operation = .asyncCancel
                    request.cancel_flags = flags
                    request.addr = targetContext

                case .cancelFD(let flags, let targetFD):
                    request.operation = .asyncCancel
                    request.cancel_flags = flags
                    request.fileDescriptor = targetFD

                case .cancelFDSlot(let flags, let target):
                    request.operation = .asyncCancel
                    request.cancel_flags = flags
                    request.rawValue.fd = Int32(target.index)

                case .cancel(let flags):
                    request.operation = .asyncCancel
                    request.cancel_flags = flags

                case .pollAdd(let file, let events, let isMultiShot, let context):
                    request.operation = .pollAdd
                    request.fileDescriptor = file
                    request.userData = context
                    if isMultiShot {
                        request.rawValue.len = SWIFT_IORING_POLL_ADD_MULTI
                    }
                    request.pollEvents = events
                }

                return request
            }
        }
    #endif
#endif
