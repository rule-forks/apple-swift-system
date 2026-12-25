// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// Internal wrappers and typedefs which help reduce #if littering in System's
// code base.

#if SYSTEM_PACKAGE_DARWIN
    public import Darwin
#elseif os(Windows)
    public import ucrt
    public import WinSDK
#elseif canImport(Glibc)
    #if os(Linux)
        import CSystemStatFS
    #endif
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

internal typealias _COffT = off_t

#if SYSTEM_PACKAGE_DARWIN
    internal var system_errno: CInt {
        get { Darwin.errno }
        set { Darwin.errno = newValue }
    }
#elseif os(Windows)
    internal var system_errno: CInt {
        get {
            var value: CInt = 0
            _ = ucrt._get_errno(&value)
            return value
        }
        set {
            _ = ucrt._set_errno(newValue)
        }
    }
#elseif canImport(Glibc)
    internal var system_errno: CInt {
        get { Glibc.errno }
        set { Glibc.errno = newValue }
    }
#elseif canImport(Musl)
    internal var system_errno: CInt {
        get { Musl.errno }
        set { Musl.errno = newValue }
    }
#elseif canImport(WASILibc)
    internal var system_errno: CInt {
        get { WASILibc.errno }
        set { WASILibc.errno = newValue }
    }
#elseif canImport(Android)
    internal var system_errno: CInt {
        get { Android.errno }
        set { Android.errno = newValue }
    }
#endif

internal func system_strlen(_ s: UnsafePointer<CChar>) -> Int {
    unsafe strlen(s)
}
internal func system_strlen(_ s: UnsafeMutablePointer<CChar>) -> Int {
    unsafe strlen(s)
}

#if !os(Windows)
    @available(System 0.0.2, *)
    @_alwaysEmitIntoClient
    internal func system_stat(_ p: UnsafePointer<CChar>, _ s: inout CInterop.Stat) -> Int32 {
        unsafe stat(p, &s)
    }
    @available(System 1.7.0, *)
    internal func system_lstat(_ p: UnsafePointer<CChar>, _ s: inout CInterop.Stat) -> Int32 {
        unsafe lstat(p, &s)
    }
    @available(System 1.7.0, *)
    internal func system_fstat(_ fd: CInt, _ s: inout CInterop.Stat) -> Int32 {
        unsafe fstat(fd, &s)
    }
    @available(System 1.7.0, *)
    internal func system_fstatat(_ fd: CInt, _ p: UnsafePointer<CChar>, _ s: inout CInterop.Stat, _ flags: CInt) -> Int32 {
        unsafe fstatat(fd, p, &s, flags)
    }

    #if !os(WASI)
        @available(System 1.9.0, *)
        internal func system_statfs(_ p: UnsafePointer<CChar>, _ s: inout CInterop.StatFS) -> Int32 {
            unsafe statfs(p, &s)
        }
        @available(System 1.9.0, *)
        internal func system_fstatfs(_ fd: CInt, _ s: inout CInterop.StatFS) -> Int32 {
            unsafe fstatfs(fd, &s)
        }
    #endif
#endif

internal func system_platform_strlen(_ s: UnsafePointer<CInterop.PlatformChar>) -> Int {
    #if os(Windows)
        return wcslen(s)
    #else
        return unsafe strlen(s)
    #endif
}

internal func system_memset(
    _ buffer: UnsafeMutableRawBufferPointer,
    to byte: UInt8
) {
    guard buffer.count > 0, let base = buffer.baseAddress else { return }
    unsafe memset(base, CInt(byte), buffer.count)
}

extension String {
    internal func _withPlatformString<Result>(
        _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
    ) rethrows -> Result {
        #if os(Windows)
            return try withCString(encodedAs: CInterop.PlatformUnicodeEncoding.self, body)
        #else
            return try withCString(body)
        #endif
    }

    internal init?(_platformString platformString: UnsafePointer<CInterop.PlatformChar>) {
        #if os(Windows)
            guard
                let strRes = String.decodeCString(
                    platformString,
                    as: CInterop.PlatformUnicodeEncoding.self,
                    repairingInvalidCodeUnits: false
                )
            else { return nil }
            assert(strRes.repairsMade == false)
            self = strRes.result
            return

        #else
            unsafe self.init(validatingCString: platformString)
        #endif
    }

    internal init(
        _errorCorrectingPlatformString platformString: UnsafePointer<CInterop.PlatformChar>
    ) {
        #if os(Windows)
            let strRes = String.decodeCString(
                platformString,
                as: CInterop.PlatformUnicodeEncoding.self,
                repairingInvalidCodeUnits: true
            )
            guard let decoded = strRes else { preconditionFailure("decoding with repair does not fail") }
            self = decoded.result
            return
        #else
            unsafe self.init(cString: platformString)
        #endif
    }
}

#if os(Windows)
    internal typealias _PlatformTLSKey = DWORD
#elseif os(WASI) && !_runtime(_multithreaded)
    internal final class _PlatformTLSKey: @unchecked Sendable {
        fileprivate init() {}
    }
    private final class TLSStorage: @unchecked Sendable {
        var storage = [ObjectIdentifier: UnsafeMutableRawPointer]()
    }
    private let sharedTLSStorage = TLSStorage()

    func pthread_setspecific(_ key: _PlatformTLSKey, _ p: UnsafeMutableRawPointer?) -> Int {
        sharedTLSStorage.storage[ObjectIdentifier(key)] = p
        return 0
    }

    func pthread_getspecific(_ key: _PlatformTLSKey) -> UnsafeMutableRawPointer? {
        sharedTLSStorage.storage[ObjectIdentifier(key)]
    }
#else
    internal typealias _PlatformTLSKey = pthread_key_t
#endif

internal func makeTLSKey() -> _PlatformTLSKey {
    #if os(Windows)
        let raw: DWORD = FlsAlloc(nil)
        if raw == FLS_OUT_OF_INDEXES {
            fatalError("Unable to create key")
        }
        return raw
    #elseif os(WASI) && !_runtime(_multithreaded)
        return _PlatformTLSKey()
    #else
        var raw = pthread_key_t()
        guard unsafe 0 == pthread_key_create(&raw, nil) else {
            fatalError("Unable to create key")
        }
        return raw
    #endif
}
internal func setTLS(_ key: _PlatformTLSKey, _ p: UnsafeMutableRawPointer?) {
    #if os(Windows)
        guard FlsSetValue(key, p) else {
            fatalError("Unable to set TLS")
        }
    #else
        guard unsafe 0 == pthread_setspecific(key, p) else {
            fatalError("Unable to set TLS")
        }
    #endif
}
internal func getTLS(_ key: _PlatformTLSKey) -> UnsafeMutableRawPointer? {
    #if os(Windows)
        return FlsGetValue(key)
    #else
        return unsafe pthread_getspecific(key)
    #endif
}
