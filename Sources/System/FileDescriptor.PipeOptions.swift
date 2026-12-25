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

    @frozen
    @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
    public struct PipeOptions: OptionSet, Sendable, Hashable, Codable {
        @_alwaysEmitIntoClient
        public var rawValue: CInt

        @_alwaysEmitIntoClient
        public init(rawValue: CInt) { self.rawValue = rawValue }

        #if !os(Windows)
            @_alwaysEmitIntoClient
            public static var nonBlocking: PipeOptions { .init(rawValue: _O_NONBLOCK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "nonBlocking")
            public static var O_NONBLOCK: PipeOptions { nonBlocking }
        #endif

        #if os(Windows)
            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "closeOnExec")
            public static var O_NOINHERIT: PipeOptions { closeOnExec }
        #endif

        #if !os(Windows) && !os(WASI) && !os(Linux) && !os(Android)
            @_alwaysEmitIntoClient
            public static var closeOnFork: PipeOptions { .init(rawValue: _O_CLOFORK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "closeOnFork")
            public static var O_CLOFORK: PipeOptions { closeOnFork }
        #endif
    }
}

@available(System 0.0.1, *)
@available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
extension FileDescriptor.PipeOptions {

    @_alwaysEmitIntoClient
    public static var closeOnExec: FileDescriptor.PipeOptions { .init(rawValue: _O_CLOEXEC) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "closeOnExec")
    public static var O_CLOEXEC: FileDescriptor.PipeOptions { closeOnExec }
}

@available(System 0.0.1, *)
extension CInt {
    @inlinable internal init(_ brand: FileDescriptor.PipeOptions) { self = brand.rawValue }
}
