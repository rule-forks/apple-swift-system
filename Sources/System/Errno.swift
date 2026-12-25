// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@frozen
@available(System 0.0.1, *)
public struct Errno: RawRepresentable, Error, Hashable, Codable {
    @_alwaysEmitIntoClient
    public let rawValue: CInt

    @_alwaysEmitIntoClient
    public init(rawValue: CInt) { self.rawValue = rawValue }

    #if SYSTEM_PACKAGE_DARWIN
        @_alwaysEmitIntoClient
        public static var notUsed: Errno { .init(rawValue: _ERRNO_NOT_USED) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "notUsed")
        public static var ERRNO_NOT_USED: Errno { notUsed }
    #endif

    #if !os(Windows) && !os(WASI)
        @_alwaysEmitIntoClient
        public static var notBlockDevice: Errno { .init(rawValue: _ENOTBLK) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "notBlockDevice")
        public static var ENOTBLK: Errno { notBlockDevice }
    #endif

    #if !os(Windows)
        @_alwaysEmitIntoClient
        public static var inappropriateIOCTLForDevice: Errno { .init(rawValue: _ENOTTY) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "inappropriateIOCTLForDevice")
        public static var ENOTTY: Errno { inappropriateIOCTLForDevice }

        @_alwaysEmitIntoClient
        public static var textFileBusy: Errno { .init(rawValue: _ETXTBSY) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "textFileBusy")
        public static var ETXTBSY: Errno { textFileBusy }
    #endif

    #if !os(WASI)
        @_alwaysEmitIntoClient
        public static var socketTypeNotSupported: Errno { .init(rawValue: _ESOCKTNOSUPPORT) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "socketTypeNotSupported")
        public static var ESOCKTNOSUPPORT: Errno { socketTypeNotSupported }
    #endif

    #if !os(WASI)
        @_alwaysEmitIntoClient
        public static var protocolFamilyNotSupported: Errno { .init(rawValue: _EPFNOSUPPORT) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "protocolFamilyNotSupported")
        public static var EPFNOSUPPORT: Errno { protocolFamilyNotSupported }
    #endif

    #if !os(WASI)
        @_alwaysEmitIntoClient
        public static var socketShutdown: Errno { .init(rawValue: _ESHUTDOWN) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "socketShutdown")
        public static var ESHUTDOWN: Errno { socketShutdown }
    #endif

    #if !os(WASI)
        @_alwaysEmitIntoClient
        public static var hostIsDown: Errno { .init(rawValue: _EHOSTDOWN) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "hostIsDown")
        public static var EHOSTDOWN: Errno { hostIsDown }
    #endif

    #if SYSTEM_PACKAGE_DARWIN
        @_alwaysEmitIntoClient
        public static var tooManyProcesses: Errno { .init(rawValue: _EPROCLIM) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "tooManyProcesses")
        public static var EPROCLIM: Errno { tooManyProcesses }
    #endif

    #if !os(WASI)
        @_alwaysEmitIntoClient
        public static var tooManyUsers: Errno { .init(rawValue: _EUSERS) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "tooManyUsers")
        public static var EUSERS: Errno { tooManyUsers }
    #endif

    #if SYSTEM_PACKAGE_DARWIN

        @_alwaysEmitIntoClient
        public static var rpcUnsuccessful: Errno { .init(rawValue: _EBADRPC) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "rpcUnsuccessful")
        public static var EBADRPC: Errno { rpcUnsuccessful }

        @_alwaysEmitIntoClient
        public static var rpcVersionMismatch: Errno { .init(rawValue: _ERPCMISMATCH) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "rpcVersionMismatch")
        public static var ERPCMISMATCH: Errno { rpcVersionMismatch }

        @_alwaysEmitIntoClient
        public static var rpcProgramUnavailable: Errno { .init(rawValue: _EPROGUNAVAIL) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "rpcProgramUnavailable")
        public static var EPROGUNAVAIL: Errno { rpcProgramUnavailable }

        @_alwaysEmitIntoClient
        public static var rpcProgramVersionMismatch: Errno { .init(rawValue: _EPROGMISMATCH) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "rpcProgramVersionMismatch")
        public static var EPROGMISMATCH: Errno { rpcProgramVersionMismatch }

        @_alwaysEmitIntoClient
        public static var rpcProcedureUnavailable: Errno { .init(rawValue: _EPROCUNAVAIL) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "rpcProcedureUnavailable")
        public static var EPROCUNAVAIL: Errno { rpcProcedureUnavailable }
    #endif

    #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
        @_alwaysEmitIntoClient
        public static var badFileTypeOrFormat: Errno { .init(rawValue: _EFTYPE) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "badFileTypeOrFormat")
        public static var EFTYPE: Errno { badFileTypeOrFormat }
    #endif

    #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
        @_alwaysEmitIntoClient
        public static var authenticationError: Errno { .init(rawValue: _EAUTH) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "authenticationError")
        public static var EAUTH: Errno { authenticationError }

        @_alwaysEmitIntoClient
        public static var needAuthenticator: Errno { .init(rawValue: _ENEEDAUTH) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "needAuthenticator")
        public static var ENEEDAUTH: Errno { needAuthenticator }
    #endif

    #if SYSTEM_PACKAGE_DARWIN
        @_alwaysEmitIntoClient
        public static var devicePowerIsOff: Errno { .init(rawValue: _EPWROFF) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "devicePowerIsOff")
        public static var EPWROFF: Errno { devicePowerIsOff }

        @_alwaysEmitIntoClient
        public static var deviceError: Errno { .init(rawValue: _EDEVERR) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "deviceError")
        public static var EDEVERR: Errno { deviceError }
    #endif

    #if !os(Windows)
        @_alwaysEmitIntoClient
        public static var overflow: Errno { .init(rawValue: _EOVERFLOW) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "overflow")
        public static var EOVERFLOW: Errno { overflow }
    #endif

    #if SYSTEM_PACKAGE_DARWIN
        @_alwaysEmitIntoClient
        public static var badExecutable: Errno { .init(rawValue: _EBADEXEC) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "badExecutable")
        public static var EBADEXEC: Errno { badExecutable }

        @_alwaysEmitIntoClient
        public static var badCPUType: Errno { .init(rawValue: _EBADARCH) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "badCPUType")
        public static var EBADARCH: Errno { badCPUType }

        @_alwaysEmitIntoClient
        public static var sharedLibraryVersionMismatch: Errno { .init(rawValue: _ESHLIBVERS) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "sharedLibraryVersionMismatch")
        public static var ESHLIBVERS: Errno { sharedLibraryVersionMismatch }

        @_alwaysEmitIntoClient
        public static var malformedMachO: Errno { .init(rawValue: _EBADMACHO) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "malformedMachO")
        public static var EBADMACHO: Errno { malformedMachO }
    #endif

    #if !os(Windows)
        @_alwaysEmitIntoClient
        public static var identifierRemoved: Errno { .init(rawValue: _EIDRM) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "identifierRemoved")
        public static var EIDRM: Errno { identifierRemoved }

        @_alwaysEmitIntoClient
        public static var noMessage: Errno { .init(rawValue: _ENOMSG) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "noMessage")
        public static var ENOMSG: Errno { noMessage }
    #endif

    #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
        @_alwaysEmitIntoClient
        public static var attributeNotFound: Errno { .init(rawValue: _ENOATTR) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "attributeNotFound")
        public static var ENOATTR: Errno { attributeNotFound }
    #endif

    #if !os(Windows)
        @_alwaysEmitIntoClient
        public static var badMessage: Errno { .init(rawValue: _EBADMSG) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "badMessage")
        public static var EBADMSG: Errno { badMessage }

        #if !os(OpenBSD)
            @_alwaysEmitIntoClient
            public static var multiHop: Errno { .init(rawValue: _EMULTIHOP) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "multiHop")
            public static var EMULTIHOP: Errno { multiHop }

            #if !os(WASI) && !os(FreeBSD)
                @_alwaysEmitIntoClient
                public static var noData: Errno { .init(rawValue: _ENODATA) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "noData")
                public static var ENODATA: Errno { noData }
            #endif

            @_alwaysEmitIntoClient
            public static var noLink: Errno { .init(rawValue: _ENOLINK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "noLink")
            public static var ENOLINK: Errno { noLink }

            #if !os(WASI) && !os(FreeBSD)
                @_alwaysEmitIntoClient
                public static var noStreamResources: Errno { .init(rawValue: _ENOSR) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "noStreamResources")
                public static var ENOSR: Errno { noStreamResources }

                @_alwaysEmitIntoClient
                public static var notStream: Errno { .init(rawValue: _ENOSTR) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "notStream")
                public static var ENOSTR: Errno { notStream }
            #endif
        #endif

        @_alwaysEmitIntoClient
        public static var protocolError: Errno { .init(rawValue: _EPROTO) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "protocolError")
        public static var EPROTO: Errno { protocolError }

        #if !os(OpenBSD) && !os(WASI) && !os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var timeout: Errno { .init(rawValue: _ETIME) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "timeout")
            public static var ETIME: Errno { timeout }
        #endif
    #endif
}

@available(System 0.0.1, *)
extension Errno {
    @_alwaysEmitIntoClient
    public static var wouldBlock: Errno { .init(rawValue: _EWOULDBLOCK) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "wouldBlock")
    public static var EWOULDBLOCK: Errno { wouldBlock }

    #if !os(WASI)
        @_alwaysEmitIntoClient
        public static var tooManyReferences: Errno { .init(rawValue: _ETOOMANYREFS) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "tooManyReferences")
        public static var ETOOMANYREFS: Errno { tooManyReferences }

        @_alwaysEmitIntoClient
        public static var tooManyRemoteLevels: Errno { .init(rawValue: _EREMOTE) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "tooManyRemoteLevels")
        public static var EREMOTE: Errno { tooManyRemoteLevels }
    #endif

    #if SYSTEM_PACKAGE_DARWIN
        @_alwaysEmitIntoClient
        public static var noSuchPolicy: Errno { .init(rawValue: _ENOPOLICY) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "noSuchPolicy")
        public static var ENOPOLICY: Errno { noSuchPolicy }
    #endif

    #if !os(Windows)
        @_alwaysEmitIntoClient
        public static var notRecoverable: Errno { .init(rawValue: _ENOTRECOVERABLE) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "notRecoverable")
        public static var ENOTRECOVERABLE: Errno { notRecoverable }

        @_alwaysEmitIntoClient
        public static var previousOwnerDied: Errno { .init(rawValue: _EOWNERDEAD) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "previousOwnerDied")
        public static var EOWNERDEAD: Errno { previousOwnerDied }
    #endif

    #if os(FreeBSD)
        @_alwaysEmitIntoClient
        public static var notCapable: Errno { .init(rawValue: _ENOTCAPABLE) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "notCapable")
        public static var ENOTCAPABLE: Errno { notCapable }

        @_alwaysEmitIntoClient
        public static var capabilityMode: Errno { .init(rawValue: _ECAPMODE) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "capabilityMode")
        public static var ECAPMODE: Errno { capabilityMode }

        @_alwaysEmitIntoClient
        public static var integrityCheckFailed: Errno { .init(rawValue: _EINTEGRITY) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "integrityCheckFailed")
        public static var EINTEGRITY: Errno { integrityCheckFailed }
    #endif

    #if SYSTEM_PACKAGE_DARWIN
        @_alwaysEmitIntoClient
        public static var outputQueueFull: Errno { .init(rawValue: _EQFULL) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "outputQueueFull")
        public static var EQFULL: Errno { outputQueueFull }
    #endif

    #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
        @_alwaysEmitIntoClient
        public static var lastErrnoValue: Errno { .init(rawValue: _ELAST) }

        @_alwaysEmitIntoClient
        @available(*, unavailable, renamed: "lastErrnoValue")
        public static var ELAST: Errno { lastErrnoValue }
    #endif
}

@available(System 0.0.1, *)
extension Errno {

    internal static var current: Errno {
        get { Errno(rawValue: system_errno) }
        set { system_errno = CInt(newValue) }
    }
}

@available(System 0.0.1, *)
extension Errno {
    public var _code: Int { Int(rawValue) }

    public var _domain: String { "NSPOSIXErrorDomain" }
}

@available(System 0.0.1, *)
extension Errno: CustomStringConvertible, CustomDebugStringConvertible {
    @inline(never)
    public var description: String {
        let message = unsafe String(_unsafeUninitializedCapacity: 256) { buffer in
            let capacity = buffer.count
            unsafe buffer.withMemoryRebound(to: CChar.self) { buffer in
                guard let base = buffer.baseAddress else { preconditionFailure("a capacity of 256 has a base address") }
                _ = unsafe system_strerror_r(self.rawValue, base, capacity)
            }
            return unsafe UnsafeBufferPointer(buffer).firstIndex(of: 0) ?? 0
        }
        return message.isEmpty ? "unknown error" : message
    }

    public var debugDescription: String { self.description }
}

@available(System 0.0.1, *)
extension Errno {
    @_alwaysEmitIntoClient
    public static func ~= (_ lhs: Errno, _ rhs: any Error) -> Bool {
        guard let value = rhs as? Errno else { return false }
        return lhs == value
    }
}

@available(System 0.0.1, *)
extension Errno {

    @_alwaysEmitIntoClient
    public static var notPermitted: Errno { .init(rawValue: _EPERM) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "notPermitted")
    public static var EPERM: Errno { notPermitted }

    @_alwaysEmitIntoClient
    public static var noSuchFileOrDirectory: Errno { .init(rawValue: _ENOENT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noSuchFileOrDirectory")
    public static var ENOENT: Errno { noSuchFileOrDirectory }

    @_alwaysEmitIntoClient
    public static var noSuchProcess: Errno { .init(rawValue: _ESRCH) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noSuchProcess")
    public static var ESRCH: Errno { noSuchProcess }

    @_alwaysEmitIntoClient
    public static var interrupted: Errno { .init(rawValue: _EINTR) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "interrupted")
    public static var EINTR: Errno { interrupted }

    @_alwaysEmitIntoClient
    public static var ioError: Errno { .init(rawValue: _EIO) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "ioError")
    public static var EIO: Errno { ioError }

    @_alwaysEmitIntoClient
    public static var noSuchAddressOrDevice: Errno { .init(rawValue: _ENXIO) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noSuchAddressOrDevice")
    public static var ENXIO: Errno { noSuchAddressOrDevice }

    @_alwaysEmitIntoClient
    public static var argListTooLong: Errno { .init(rawValue: _E2BIG) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "argListTooLong")
    public static var E2BIG: Errno { argListTooLong }

    @_alwaysEmitIntoClient
    public static var execFormatError: Errno { .init(rawValue: _ENOEXEC) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "execFormatError")
    public static var ENOEXEC: Errno { execFormatError }

    @_alwaysEmitIntoClient
    public static var badFileDescriptor: Errno { .init(rawValue: _EBADF) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "badFileDescriptor")
    public static var EBADF: Errno { badFileDescriptor }

    @_alwaysEmitIntoClient
    public static var noChildProcess: Errno { .init(rawValue: _ECHILD) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noChildProcess")
    public static var ECHILD: Errno { noChildProcess }

    @_alwaysEmitIntoClient
    public static var deadlock: Errno { .init(rawValue: _EDEADLK) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "deadlock")
    public static var EDEADLK: Errno { deadlock }

    @_alwaysEmitIntoClient
    public static var noMemory: Errno { .init(rawValue: _ENOMEM) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noMemory")
    public static var ENOMEM: Errno { noMemory }

    @_alwaysEmitIntoClient
    public static var permissionDenied: Errno { .init(rawValue: _EACCES) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "permissionDenied")
    public static var EACCES: Errno { permissionDenied }

    @_alwaysEmitIntoClient
    public static var badAddress: Errno { .init(rawValue: _EFAULT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "badAddress")
    public static var EFAULT: Errno { badAddress }

    @_alwaysEmitIntoClient
    public static var resourceBusy: Errno { .init(rawValue: _EBUSY) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "resourceBusy")
    public static var EBUSY: Errno { resourceBusy }

    @_alwaysEmitIntoClient
    public static var fileExists: Errno { .init(rawValue: _EEXIST) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "fileExists")
    public static var EEXIST: Errno { fileExists }

    @_alwaysEmitIntoClient
    public static var improperLink: Errno { .init(rawValue: _EXDEV) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "improperLink")
    public static var EXDEV: Errno { improperLink }

    @_alwaysEmitIntoClient
    public static var operationNotSupportedByDevice: Errno { .init(rawValue: _ENODEV) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "operationNotSupportedByDevice")
    public static var ENODEV: Errno { operationNotSupportedByDevice }

    @_alwaysEmitIntoClient
    public static var notDirectory: Errno { .init(rawValue: _ENOTDIR) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "notDirectory")
    public static var ENOTDIR: Errno { notDirectory }

    @_alwaysEmitIntoClient
    public static var isDirectory: Errno { .init(rawValue: _EISDIR) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "isDirectory")
    public static var EISDIR: Errno { isDirectory }

    @_alwaysEmitIntoClient
    public static var invalidArgument: Errno { .init(rawValue: _EINVAL) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "invalidArgument")
    public static var EINVAL: Errno { invalidArgument }

    @_alwaysEmitIntoClient
    public static var tooManyOpenFilesInSystem: Errno { .init(rawValue: _ENFILE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "tooManyOpenFilesInSystem")
    public static var ENFILE: Errno { tooManyOpenFilesInSystem }

    @_alwaysEmitIntoClient
    public static var tooManyOpenFiles: Errno { .init(rawValue: _EMFILE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "tooManyOpenFiles")
    public static var EMFILE: Errno { tooManyOpenFiles }

    @_alwaysEmitIntoClient
    public static var fileTooLarge: Errno { .init(rawValue: _EFBIG) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "fileTooLarge")
    public static var EFBIG: Errno { fileTooLarge }

    @_alwaysEmitIntoClient
    public static var noSpace: Errno { .init(rawValue: _ENOSPC) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noSpace")
    public static var ENOSPC: Errno { noSpace }

    @_alwaysEmitIntoClient
    public static var illegalSeek: Errno { .init(rawValue: _ESPIPE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "illegalSeek")
    public static var ESPIPE: Errno { illegalSeek }

    @_alwaysEmitIntoClient
    public static var readOnlyFileSystem: Errno { .init(rawValue: _EROFS) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "readOnlyFileSystem")
    public static var EROFS: Errno { readOnlyFileSystem }

    @_alwaysEmitIntoClient
    public static var tooManyLinks: Errno { .init(rawValue: _EMLINK) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "tooManyLinks")
    public static var EMLINK: Errno { tooManyLinks }

    @_alwaysEmitIntoClient
    public static var brokenPipe: Errno { .init(rawValue: _EPIPE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "brokenPipe")
    public static var EPIPE: Errno { brokenPipe }

    @_alwaysEmitIntoClient
    public static var outOfDomain: Errno { .init(rawValue: _EDOM) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "outOfDomain")
    public static var EDOM: Errno { outOfDomain }

    @_alwaysEmitIntoClient
    public static var outOfRange: Errno { .init(rawValue: _ERANGE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "outOfRange")
    public static var ERANGE: Errno { outOfRange }

    @_alwaysEmitIntoClient
    public static var resourceTemporarilyUnavailable: Errno { .init(rawValue: _EAGAIN) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "resourceTemporarilyUnavailable")
    public static var EAGAIN: Errno { resourceTemporarilyUnavailable }

    @_alwaysEmitIntoClient
    public static var nowInProgress: Errno { .init(rawValue: _EINPROGRESS) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "nowInProgress")
    public static var EINPROGRESS: Errno { nowInProgress }

    @_alwaysEmitIntoClient
    public static var alreadyInProcess: Errno { .init(rawValue: _EALREADY) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "alreadyInProcess")
    public static var EALREADY: Errno { alreadyInProcess }

    @_alwaysEmitIntoClient
    public static var notSocket: Errno { .init(rawValue: _ENOTSOCK) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "notSocket")
    public static var ENOTSOCK: Errno { notSocket }

    @_alwaysEmitIntoClient
    public static var addressRequired: Errno { .init(rawValue: _EDESTADDRREQ) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "addressRequired")
    public static var EDESTADDRREQ: Errno { addressRequired }

    @_alwaysEmitIntoClient
    public static var messageTooLong: Errno { .init(rawValue: _EMSGSIZE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "messageTooLong")
    public static var EMSGSIZE: Errno { messageTooLong }

    @_alwaysEmitIntoClient
    public static var protocolWrongTypeForSocket: Errno { .init(rawValue: _EPROTOTYPE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "protocolWrongTypeForSocket")
    public static var EPROTOTYPE: Errno { protocolWrongTypeForSocket }

    @_alwaysEmitIntoClient
    public static var protocolNotAvailable: Errno { .init(rawValue: _ENOPROTOOPT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "protocolNotAvailable")
    public static var ENOPROTOOPT: Errno { protocolNotAvailable }

    @_alwaysEmitIntoClient
    public static var protocolNotSupported: Errno { .init(rawValue: _EPROTONOSUPPORT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "protocolNotSupported")
    public static var EPROTONOSUPPORT: Errno { protocolNotSupported }

    @_alwaysEmitIntoClient
    public static var notSupported: Errno { .init(rawValue: _ENOTSUP) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "notSupported")
    public static var ENOTSUP: Errno { notSupported }

    @_alwaysEmitIntoClient
    public static var addressFamilyNotSupported: Errno { .init(rawValue: _EAFNOSUPPORT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "addressFamilyNotSupported")
    public static var EAFNOSUPPORT: Errno { addressFamilyNotSupported }

    @_alwaysEmitIntoClient
    public static var addressInUse: Errno { .init(rawValue: _EADDRINUSE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "addressInUse")
    public static var EADDRINUSE: Errno { addressInUse }

    @_alwaysEmitIntoClient
    public static var addressNotAvailable: Errno { .init(rawValue: _EADDRNOTAVAIL) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "addressNotAvailable")
    public static var EADDRNOTAVAIL: Errno { addressNotAvailable }

    @_alwaysEmitIntoClient
    public static var networkDown: Errno { .init(rawValue: _ENETDOWN) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "networkDown")
    public static var ENETDOWN: Errno { networkDown }

    @_alwaysEmitIntoClient
    public static var networkUnreachable: Errno { .init(rawValue: _ENETUNREACH) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "networkUnreachable")
    public static var ENETUNREACH: Errno { networkUnreachable }

    @_alwaysEmitIntoClient
    public static var networkReset: Errno { .init(rawValue: _ENETRESET) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "networkReset")
    public static var ENETRESET: Errno { networkReset }

    @_alwaysEmitIntoClient
    public static var connectionAbort: Errno { .init(rawValue: _ECONNABORTED) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "connectionAbort")
    public static var ECONNABORTED: Errno { connectionAbort }

    @_alwaysEmitIntoClient
    public static var connectionReset: Errno { .init(rawValue: _ECONNRESET) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "connectionReset")
    public static var ECONNRESET: Errno { connectionReset }

    @_alwaysEmitIntoClient
    public static var noBufferSpace: Errno { .init(rawValue: _ENOBUFS) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noBufferSpace")
    public static var ENOBUFS: Errno { noBufferSpace }

    @_alwaysEmitIntoClient
    public static var socketIsConnected: Errno { .init(rawValue: _EISCONN) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "socketIsConnected")
    public static var EISCONN: Errno { socketIsConnected }

    @_alwaysEmitIntoClient
    public static var socketNotConnected: Errno { .init(rawValue: _ENOTCONN) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "socketNotConnected")
    public static var ENOTCONN: Errno { socketNotConnected }

    @_alwaysEmitIntoClient
    public static var timedOut: Errno { .init(rawValue: _ETIMEDOUT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "timedOut")
    public static var ETIMEDOUT: Errno { timedOut }

    @_alwaysEmitIntoClient
    public static var connectionRefused: Errno { .init(rawValue: _ECONNREFUSED) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "connectionRefused")
    public static var ECONNREFUSED: Errno { connectionRefused }

    @_alwaysEmitIntoClient
    public static var tooManySymbolicLinkLevels: Errno { .init(rawValue: _ELOOP) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "tooManySymbolicLinkLevels")
    public static var ELOOP: Errno { tooManySymbolicLinkLevels }

    @_alwaysEmitIntoClient
    public static var fileNameTooLong: Errno { .init(rawValue: _ENAMETOOLONG) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "fileNameTooLong")
    public static var ENAMETOOLONG: Errno { fileNameTooLong }

    @_alwaysEmitIntoClient
    public static var noRouteToHost: Errno { .init(rawValue: _EHOSTUNREACH) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noRouteToHost")
    public static var EHOSTUNREACH: Errno { noRouteToHost }

    @_alwaysEmitIntoClient
    public static var directoryNotEmpty: Errno { .init(rawValue: _ENOTEMPTY) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "directoryNotEmpty")
    public static var ENOTEMPTY: Errno { directoryNotEmpty }

    @_alwaysEmitIntoClient
    public static var diskQuotaExceeded: Errno { .init(rawValue: _EDQUOT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "diskQuotaExceeded")
    public static var EDQUOT: Errno { diskQuotaExceeded }

    @_alwaysEmitIntoClient
    public static var staleNFSFileHandle: Errno { .init(rawValue: _ESTALE) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "staleNFSFileHandle")
    public static var ESTALE: Errno { staleNFSFileHandle }

    @_alwaysEmitIntoClient
    public static var noLocks: Errno { .init(rawValue: _ENOLCK) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noLocks")
    public static var ENOLCK: Errno { noLocks }

    @_alwaysEmitIntoClient
    public static var noFunction: Errno { .init(rawValue: _ENOSYS) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "noFunction")
    public static var ENOSYS: Errno { noFunction }

    @_alwaysEmitIntoClient
    public static var canceled: Errno { .init(rawValue: _ECANCELED) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "canceled")
    public static var ECANCELED: Errno { canceled }

    @_alwaysEmitIntoClient
    public static var illegalByteSequence: Errno { .init(rawValue: _EILSEQ) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "illegalByteSequence")
    public static var EILSEQ: Errno { illegalByteSequence }

    @_alwaysEmitIntoClient
    public static var notSupportedOnSocket: Errno { .init(rawValue: _EOPNOTSUPP) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "notSupportedOnSocket")
    public static var EOPNOTSUPP: Errno { notSupportedOnSocket }
}

@available(System 0.0.1, *)
extension CInt {
    @inlinable internal init(_ brand: Errno) { self = brand.rawValue }
}
