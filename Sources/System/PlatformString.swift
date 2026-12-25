// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.2, *)
extension String {
    @_disfavoredOverload
    public init(platformString: UnsafePointer<CInterop.PlatformChar>) {
        unsafe self.init(_errorCorrectingPlatformString: platformString)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public init(platformString: [CInterop.PlatformChar]) {
        guard let _ = platformString.firstIndex(of: 0) else {
            fatalError(
                "input of String.init(platformString:) must be null-terminated"
            )
        }
        self = platformString.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { preconditionFailure("a null-terminated buffer is never empty") }
            return unsafe String(platformString: base)
        }
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use String.init(_ scalar: Unicode.Scalar)")
    public init(platformString: inout CInterop.PlatformChar) {
        guard platformString == 0 else {
            fatalError(
                "input of String.init(platformString:) must be null-terminated"
            )
        }
        self = ""
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use a copy of the String argument")
    public init(platformString: String) {
        if let nullLoc = platformString.firstIndex(of: "\0") {
            self = String(platformString[..<nullLoc])
        } else {
            self = platformString
        }
    }

    public init?(
        validatingPlatformString platformString: UnsafePointer<CInterop.PlatformChar>
    ) {
        unsafe self.init(_platformString: platformString)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public init?(
        validatingPlatformString platformString: [CInterop.PlatformChar]
    ) {
        guard let _ = platformString.firstIndex(of: 0) else {
            fatalError(
                "input of String.init(validatingPlatformString:) must be null-terminated"
            )
        }
        guard
            let string = platformString.withUnsafeBufferPointer({ buffer in
                guard let base = buffer.baseAddress else { preconditionFailure("a null-terminated buffer is never empty") }
                return unsafe String(validatingPlatformString: base)
            })
        else {
            return nil
        }
        self = string
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use String(_ scalar: Unicode.Scalar)")
    public init?(
        validatingPlatformString platformString: inout CInterop.PlatformChar
    ) {
        guard platformString == 0 else {
            fatalError(
                "input of String.init(validatingPlatformString:) must be null-terminated"
            )
        }
        self = ""
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use a copy of the String argument")
    public init?(
        validatingPlatformString platformString: String
    ) {
        if let nullLoc = platformString.firstIndex(of: "\0") {
            self = String(platformString[..<nullLoc])
        } else {
            self = platformString
        }
    }

    public func withPlatformString<Result>(
        _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
    ) rethrows -> Result {
        unsafe try _withPlatformString(body)
    }

}

@available(System 0.0.2, *)
extension CInterop.PlatformChar {
    internal var _platformCodeUnit: CInterop.PlatformUnicodeEncoding.CodeUnit {
        #if os(Windows)
            return self
        #else
            return CInterop.PlatformUnicodeEncoding.CodeUnit(bitPattern: self)
        #endif
    }
}

@available(System 0.0.2, *)
extension CInterop.PlatformUnicodeEncoding.CodeUnit {
    internal var _platformChar: CInterop.PlatformChar {
        #if os(Windows)
            return self
        #else
            return CInterop.PlatformChar(bitPattern: self)
        #endif
    }
}

internal protocol _PlatformStringable {
    func _withPlatformString<Result>(
        _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
    ) rethrows -> Result

    init?(_platformString: UnsafePointer<CInterop.PlatformChar>)
}
extension String: _PlatformStringable {}
