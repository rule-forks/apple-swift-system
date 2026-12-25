// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.1, *)
extension FileDescriptor {
    @_alwaysEmitIntoClient
    public static func open(
        _ path: FilePath,
        _ mode: FileDescriptor.AccessMode,
        options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
        permissions: FilePermissions? = nil,
        retryOnInterrupt: Bool = true
    ) throws -> FileDescriptor {
        #if !os(Windows)
            return unsafe try path.withCString {
                unsafe try FileDescriptor.open(
                    $0,
                    mode,
                    options: options,
                    permissions: permissions,
                    retryOnInterrupt: retryOnInterrupt
                )
            }
        #else
            return try path.withPlatformString {
                try FileDescriptor.open(
                    $0,
                    mode,
                    options: options,
                    permissions: permissions,
                    retryOnInterrupt: retryOnInterrupt
                )
            }
        #endif
    }

    #if !os(Windows)

        @_alwaysEmitIntoClient
        public static func open(
            _ path: UnsafePointer<CChar>,
            _ mode: FileDescriptor.AccessMode,
            options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
            permissions: FilePermissions? = nil,
            retryOnInterrupt: Bool = true
        ) throws -> FileDescriptor {
            unsafe try FileDescriptor._open(
                path,
                mode,
                options: options,
                permissions: permissions,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _open(
            _ path: UnsafePointer<CChar>,
            _ mode: FileDescriptor.AccessMode,
            options: FileDescriptor.OpenOptions,
            permissions: FilePermissions?,
            retryOnInterrupt: Bool
        ) -> Result<FileDescriptor, Errno> {
            let oFlag = CInt(mode) | CInt(options)
            let descOrError: Result<CInt, Errno> = valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
                if let permissions {
                    return unsafe system_open(path, oFlag, permissions.rawValue)
                }
                if options.contains(.create) {
                    fatalError(
                        "FileDescriptor.open: 'permissions' must not be nil when 'options' contains '.create'"
                    )
                }
                return unsafe system_open(path, oFlag)
            }
            return descOrError.map { FileDescriptor(rawValue: $0) }
        }
    #else
        @_alwaysEmitIntoClient
        public static func open(
            _ path: UnsafePointer<CInterop.PlatformChar>,
            _ mode: FileDescriptor.AccessMode,
            options: FileDescriptor.OpenOptions = FileDescriptor.OpenOptions(),
            permissions: FilePermissions? = nil,
            retryOnInterrupt: Bool = true
        ) throws -> FileDescriptor {
            try FileDescriptor._open(
                path,
                mode,
                options: options,
                permissions: permissions,
                retryOnInterrupt: retryOnInterrupt
            ).get()
        }

        @usableFromInline
        internal static func _open(
            _ path: UnsafePointer<CInterop.PlatformChar>,
            _ mode: FileDescriptor.AccessMode,
            options: FileDescriptor.OpenOptions,
            permissions: FilePermissions?,
            retryOnInterrupt: Bool
        ) -> Result<FileDescriptor, Errno> {
            let oFlag = CInt(mode) | CInt(options)
            let descOrError: Result<CInt, Errno> = valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
                if let permissions {
                    return system_open(path, oFlag, permissions.rawValue)
                }
                return system_open(path, oFlag)
            }
            return descOrError.map { FileDescriptor(rawValue: $0) }
        }
    #endif

    @_alwaysEmitIntoClient
    public func close() throws { try _close().get() }

    @usableFromInline
    internal func _close() -> Result<(), Errno> {
        nothingOrErrno(retryOnInterrupt: false) { system_close(self.rawValue) }
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public func seek(
        offset: Int64,
        from whence: FileDescriptor.SeekOrigin
    ) throws -> Int64 {
        try _seek(offset: offset, from: whence).get()
    }

    @usableFromInline
    internal func _seek(
        offset: Int64,
        from whence: FileDescriptor.SeekOrigin
    ) -> Result<Int64, Errno> {
        valueOrErrno(retryOnInterrupt: false) {
            Int64(system_lseek(self.rawValue, _COffT(offset), CInt(whence)))
        }
    }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "seek")
    public func lseek(
        offset: Int64,
        from whence: FileDescriptor.SeekOrigin
    ) throws -> Int64 {
        try seek(offset: offset, from: whence)
    }

    @_alwaysEmitIntoClient
    public func read(
        into buffer: UnsafeMutableRawBufferPointer,
        retryOnInterrupt: Bool = true
    ) throws -> Int {
        unsafe try _read(into: buffer, retryOnInterrupt: retryOnInterrupt).get()
    }

    @usableFromInline
    internal func _read(
        into buffer: UnsafeMutableRawBufferPointer,
        retryOnInterrupt: Bool
    ) -> Result<Int, Errno> {
        valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
            unsafe system_read(self.rawValue, buffer.baseAddress, buffer.count)
        }
    }

    @_alwaysEmitIntoClient
    public func read(
        fromAbsoluteOffset offset: Int64,
        into buffer: UnsafeMutableRawBufferPointer,
        retryOnInterrupt: Bool = true
    ) throws -> Int {
        unsafe try _read(
            fromAbsoluteOffset: offset,
            into: buffer,
            retryOnInterrupt: retryOnInterrupt
        ).get()
    }

    @usableFromInline
    internal func _read(
        fromAbsoluteOffset offset: Int64,
        into buffer: UnsafeMutableRawBufferPointer,
        retryOnInterrupt: Bool
    ) -> Result<Int, Errno> {
        valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
            unsafe system_pread(self.rawValue, buffer.baseAddress, buffer.count, _COffT(offset))
        }
    }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "read")
    public func pread(
        fromAbsoluteOffset offset: Int64,
        into buffer: UnsafeMutableRawBufferPointer,
        retryOnInterrupt: Bool = true
    ) throws -> Int {
        unsafe try read(
            fromAbsoluteOffset: offset,
            into: buffer,
            retryOnInterrupt: retryOnInterrupt
        )
    }

    @_alwaysEmitIntoClient
    public func write(
        _ buffer: UnsafeRawBufferPointer,
        retryOnInterrupt: Bool = true
    ) throws -> Int {
        unsafe try _write(buffer, retryOnInterrupt: retryOnInterrupt).get()
    }

    @usableFromInline
    internal func _write(
        _ buffer: UnsafeRawBufferPointer,
        retryOnInterrupt: Bool
    ) -> Result<Int, Errno> {
        valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
            unsafe system_write(self.rawValue, buffer.baseAddress, buffer.count)
        }
    }

    @_alwaysEmitIntoClient
    public func write(
        toAbsoluteOffset offset: Int64,
        _ buffer: UnsafeRawBufferPointer,
        retryOnInterrupt: Bool = true
    ) throws -> Int {
        unsafe try _write(toAbsoluteOffset: offset, buffer, retryOnInterrupt: retryOnInterrupt).get()
    }

    @usableFromInline
    internal func _write(
        toAbsoluteOffset offset: Int64,
        _ buffer: UnsafeRawBufferPointer,
        retryOnInterrupt: Bool
    ) -> Result<Int, Errno> {
        valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
            unsafe system_pwrite(self.rawValue, buffer.baseAddress, buffer.count, _COffT(offset))
        }
    }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "write")
    public func pwrite(
        toAbsoluteOffset offset: Int64,
        into buffer: UnsafeRawBufferPointer,
        retryOnInterrupt: Bool = true
    ) throws -> Int {
        unsafe try write(
            toAbsoluteOffset: offset,
            buffer,
            retryOnInterrupt: retryOnInterrupt
        )
    }
}

#if !os(WASI)
    @available(System 0.0.2, *)
    extension FileDescriptor {
        @_alwaysEmitIntoClient
        @available(System 0.0.2, *)
        public func duplicate(
            as target: FileDescriptor? = nil,
            retryOnInterrupt: Bool = true
        ) throws -> FileDescriptor {
            try _duplicate(as: target, retryOnInterrupt: retryOnInterrupt).get()
        }

        @available(Windows, unavailable)
        @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
        @_alwaysEmitIntoClient
        @discardableResult
        public func duplicate(
            as target: FileDescriptor,
            options: DuplicateOptions,
            retryOnInterrupt: Bool = true
        ) throws(Errno) -> FileDescriptor {
            let result = _duplicate(
                as: target,
                options: CInt(options),
                retryOnInterrupt: retryOnInterrupt
            )
            return try result.get()
        }

        @available(System 0.0.2, *)
        @usableFromInline
        internal func _duplicate(
            as target: FileDescriptor?,
            retryOnInterrupt: Bool
        ) -> Result<FileDescriptor, Errno> {
            valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
                if let target {
                    system_dup2(self.rawValue, target.rawValue)
                } else {
                    system_dup(self.rawValue)
                }
            }.map(FileDescriptor.init(rawValue:))
        }

        @available(Windows, unavailable)
        @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
        @usableFromInline
        internal func _duplicate(
            as target: FileDescriptor,
            options: Int32,
            retryOnInterrupt: Bool
        ) -> Result<FileDescriptor, Errno> {
            valueOrErrno(retryOnInterrupt: retryOnInterrupt) {
                system_dup3(self.rawValue, CInt(target), options)
            }.map(FileDescriptor.init(rawValue:))
        }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "duplicate")
        public func dup() throws -> FileDescriptor {
            fatalError("Not implemented")
        }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "duplicate")
        public func dup2() throws -> FileDescriptor {
            fatalError("Not implemented")
        }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "duplicate")
        public func dup3() throws -> FileDescriptor {
            fatalError("Not implemented")
        }
    }
#endif

#if !os(WASI)
    @available(System 1.1.0, *)
    extension FileDescriptor {
        @_alwaysEmitIntoClient
        @available(System 1.1.0, *)
        public static func pipe() throws -> (readEnd: FileDescriptor, writeEnd: FileDescriptor) {
            try _pipe().get()
        }

        @_alwaysEmitIntoClient
        @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
        public static func pipe(
            options: PipeOptions
        ) throws(Errno) -> (readEnd: FileDescriptor, writeEnd: FileDescriptor) {
            try _pipe(options: CInt(options)).get()
        }

        @available(System 1.1.0, *)
        @usableFromInline
        internal static func _pipe() -> Result<(readEnd: FileDescriptor, writeEnd: FileDescriptor), Errno> {
            var fds: (Int32, Int32) = (-1, -1)
            return withUnsafeMutablePointer(to: &fds) { pointer in
                unsafe pointer.withMemoryRebound(to: Int32.self, capacity: 2) { fds in
                    valueOrErrno(retryOnInterrupt: false) {
                        unsafe system_pipe(fds)
                    }.map { _ in unsafe (.init(rawValue: fds[0]), .init(rawValue: fds[1])) }
                }
            }
        }

        @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
        @usableFromInline
        internal static func _pipe(
            options: Int32,
        ) -> Result<(readEnd: FileDescriptor, writeEnd: FileDescriptor), Errno> {
            var fds: (Int32, Int32) = (-1, -1)
            return withUnsafeMutablePointer(to: &fds) { pointer in
                unsafe pointer.withMemoryRebound(to: Int32.self, capacity: 2) { fds in
                    valueOrErrno(retryOnInterrupt: false) {
                        unsafe system_pipe2(fds, options)
                    }.map { _ in unsafe (.init(rawValue: fds[0]), .init(rawValue: fds[1])) }
                }
            }
        }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "pipe")
        public static func pipe2() throws -> FileDescriptor {
            fatalError("Not implemented")
        }
    }
#endif

@available(System 1.2.0, *)
extension FileDescriptor {
    @available(System 1.2.0, *)
    @_alwaysEmitIntoClient
    public func resize(
        to newSize: Int64,
        retryOnInterrupt: Bool = true
    ) throws {
        try _resize(
            to: newSize,
            retryOnInterrupt: retryOnInterrupt
        ).get()
    }

    @available(System 1.2.0, *)
    @usableFromInline
    internal func _resize(
        to newSize: Int64,
        retryOnInterrupt: Bool
    ) -> Result<(), Errno> {
        nothingOrErrno(retryOnInterrupt: retryOnInterrupt) {
            system_ftruncate(self.rawValue, _COffT(newSize))
        }
    }
}

#if !os(WASI)
    extension FilePermissions {
        internal static var creationMask: FilePermissions {
            get {
                let oldMask = _umask(0o22)
                _ = _umask(oldMask)
                return FilePermissions(rawValue: oldMask)
            }
            set {
                _ = _umask(CModeT(newValue))
            }
        }

        internal static func withCreationMask<R>(
            _ permissions: FilePermissions,
            body: () throws -> R
        ) rethrows -> R {
            let oldMask = _umask(permissions.rawValue)
            defer {
                _ = _umask(oldMask)
            }
            return try body()
        }

        internal static func _umask(_ mode: CModeT) -> CModeT {
            return system_umask(mode)
        }
    }
#endif
