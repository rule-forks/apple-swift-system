// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// MARK: - Platform string

@available(System 0.0.2, *)
extension FilePath {
    public init(platformString: UnsafePointer<CInterop.PlatformChar>) {
        unsafe self.init(_platformString: platformString)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public init(platformString: [CInterop.PlatformChar]) {
        guard let _ = platformString.firstIndex(of: 0) else {
            fatalError(
                "input of FilePath.init(platformString:) must be null-terminated"
            )
        }
        self = platformString.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { preconditionFailure("a null-terminated buffer is never empty") }
            return unsafe FilePath(platformString: base)
        }
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use FilePath.init(_ scalar: Unicode.Scalar)")
    public init(platformString: inout CInterop.PlatformChar) {
        guard platformString == 0 else {
            fatalError(
                "input of FilePath.init(platformString:) must be null-terminated"
            )
        }
        self = FilePath()
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use FilePath(_: String) to create a path from a String")
    public init(platformString: String) {
        if let nullLoc = platformString.firstIndex(of: "\0") {
            self = FilePath(String(platformString[..<nullLoc]))
        } else {
            self = FilePath(platformString)
        }
    }

    #if !os(Windows)

        @_alwaysEmitIntoClient
        public func withPlatformString<Result>(
            _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
        ) rethrows -> Result {
            return unsafe try withCString(body)
        }
    #else
        public func withPlatformString<Result>(
            _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
        ) rethrows -> Result {
            return try _withPlatformString(body)
        }
    #endif
}

@available(System 0.0.2, *)
extension FilePath.Component {
    public init?(platformString: UnsafePointer<CInterop.PlatformChar>) {
        unsafe self.init(_platformString: platformString)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public init?(platformString: [CInterop.PlatformChar]) {
        guard let _ = platformString.firstIndex(of: 0) else {
            fatalError(
                "input of FilePath.Component.init?(platformString:) must be null-terminated"
            )
        }
        guard
            let component = platformString.withUnsafeBufferPointer({ buffer in
                guard let base = buffer.baseAddress else { preconditionFailure("a null-terminated buffer is never empty") }
                return unsafe FilePath.Component(platformString: base)
            })
        else {
            return nil
        }
        self = component
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use FilePath.Component.init(_ scalar: Unicode.Scalar)")
    public init?(platformString: inout CInterop.PlatformChar) {
        guard platformString == 0 else {
            fatalError(
                "input of FilePath.Component.init?(platformString:) must be null-terminated"
            )
        }
        return nil
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use FilePath.Component.init(_: String)")
    public init?(platformString: String) {
        let string: String
        if let nullLoc = platformString.firstIndex(of: "\0") {
            string = String(platformString[..<nullLoc])
        } else {
            string = platformString
        }
        guard let component = FilePath.Component(string) else { return nil }
        self = component
    }

    public func withPlatformString<Result>(
        _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
    ) rethrows -> Result {
        unsafe try _withPlatformString(body)
    }
}

@available(System 0.0.2, *)
extension FilePath.Root {
    public init?(platformString: UnsafePointer<CInterop.PlatformChar>) {
        unsafe self.init(_platformString: platformString)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public init?(platformString: [CInterop.PlatformChar]) {
        guard let _ = platformString.firstIndex(of: 0) else {
            fatalError(
                "input of FilePath.Root.init?(platformString:) must be null-terminated"
            )
        }
        guard
            let component = platformString.withUnsafeBufferPointer({ buffer in
                guard let base = buffer.baseAddress else { preconditionFailure("a null-terminated buffer is never empty") }
                return unsafe FilePath.Root(platformString: base)
            })
        else {
            return nil
        }
        self = component
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use FilePath.Root.init(_ scalar: Unicode.Scalar)")
    public init?(platformString: inout CInterop.PlatformChar) {
        guard platformString == 0 else {
            fatalError(
                "input of FilePath.Root.init?(platformString:) must be null-terminated"
            )
        }
        return nil
    }

    @inlinable
    @_alwaysEmitIntoClient
    @available(*, deprecated, message: "Use FilePath.Root.init(_: String)")
    public init?(platformString: String) {
        let string: String
        if let nullLoc = platformString.firstIndex(of: "\0") {
            string = String(platformString[..<nullLoc])
        } else {
            string = platformString
        }
        guard let root = FilePath.Root(string) else { return nil }
        self = root
    }

    public func withPlatformString<Result>(
        _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
    ) rethrows -> Result {
        unsafe try _withPlatformString(body)
    }
}

@available(System 0.0.1, *)
extension FilePath: ExpressibleByStringLiteral {
    public init(stringLiteral: String) {
        self.init(stringLiteral)
    }

    public init(_ string: String) {
        self.init(SystemString(string))
    }
}

@available(System 0.0.2, *)
extension FilePath.Component: ExpressibleByStringLiteral {
    public init(stringLiteral: String) {
        guard let s = FilePath.Component(stringLiteral) else {
            fatalError(
                """
                FilePath.Component must be created from exactly one non-root component
                """
            )
        }
        self = s
    }

    public init?(_ string: String) {
        self.init(SystemString(string))
    }
}

@available(System 0.0.2, *)
extension FilePath.Root: ExpressibleByStringLiteral {
    public init(stringLiteral: String) {
        guard let s = FilePath.Root(stringLiteral) else {
            fatalError(
                """
                FilePath.Root must be created from a root
                """
            )
        }
        self = s
    }

    public init?(_ string: String) {
        self.init(SystemString(string))
    }
}

@available(System 0.0.1, *)
extension FilePath: CustomStringConvertible, CustomDebugStringConvertible {
    @inline(never)
    public var description: String { String(decoding: self) }

    public var debugDescription: String { description.debugDescription }
}

@available(System 0.0.2, *)
extension FilePath.Component: CustomStringConvertible, CustomDebugStringConvertible {

    @inline(never)
    public var description: String { String(decoding: self) }

    public var debugDescription: String { description.debugDescription }
}

@available(System 0.0.2, *)
extension FilePath.Root: CustomStringConvertible, CustomDebugStringConvertible {

    @inline(never)
    public var description: String { String(decoding: self) }

    public var debugDescription: String { description.debugDescription }
}

@available(System 0.0.2, *)
extension FilePath {
    public var string: String {
        String(decoding: self)
    }
}

@available(System 0.0.2, *)
extension FilePath.Component {
    public var string: String {
        String(decoding: self)
    }
}

@available(System 0.0.2, *)
extension FilePath.Root {
    public var string: String {
        String(decoding: self)
    }
}

@available(System 0.0.1, *)
extension String {
    public init(decoding path: FilePath) {
        self.init(_decoding: path)
    }
}

@available(System 0.0.2, *)
extension String {
    @available(System 0.0.2, *)
    public init?(validating path: FilePath) {
        self.init(_validating: path)
    }
}

@available(System 0.0.2, *)
extension String {
    public init(decoding component: FilePath.Component) {
        self.init(_decoding: component)
    }

    public init?(validating component: FilePath.Component) {
        self.init(_validating: component)
    }
}

@available(System 0.0.2, *)
extension String {
    public init(decoding root: FilePath.Root) {
        self.init(_decoding: root)
    }

    public init?(validating root: FilePath.Root) {
        self.init(_validating: root)
    }
}

extension String {
    fileprivate init<PS: _PlatformStringable>(_decoding ps: PS) {
        self = unsafe ps._withPlatformString { unsafe String(platformString: $0) }
    }

    fileprivate init?<PS: _PlatformStringable>(_validating ps: PS) {
        guard
            let str = unsafe ps._withPlatformString(
                String.init(validatingPlatformString:)
            )
        else {
            return nil
        }
        self = str
    }
}

@available(System 0.0.1, *)
extension String {
    @available(*, deprecated, renamed: "init(decoding:)")
    public init(_ path: FilePath) { self.init(decoding: path) }

    @available(*, deprecated, renamed: "init(validating:)")
    public init?(validatingUTF8 path: FilePath) { self.init(validating: path) }
}

#if !os(Windows)
    @available(System 0.0.1, *)
    extension FilePath {
        @available(*, deprecated, renamed: "init(platformString:)")
        public init(cString: UnsafePointer<CChar>) {
            unsafe self.init(platformString: cString)
        }

        @available(*, deprecated, renamed: "init(platformString:)")
        public init(cString: [CChar]) {
            self.init(platformString: cString)
        }

        @available(*, deprecated, renamed: "init(platformString:)")
        public init(cString: inout CChar) {
            self.init(platformString: &cString)
        }

        @available(*, deprecated, renamed: "init(platformString:)")
        public init(cString: String) {
            self.init(platformString: cString)
        }

        public func withCString<Result>(
            _ body: (UnsafePointer<CChar>) throws -> Result
        ) rethrows -> Result {
            return unsafe try _withPlatformString(body)
        }
    }
#endif
