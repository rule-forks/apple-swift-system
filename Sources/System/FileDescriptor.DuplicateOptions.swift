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
    @available(Windows, unavailable)
    @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
    public struct DuplicateOptions: OptionSet, Sendable, Hashable, Codable {
        @_alwaysEmitIntoClient
        public var rawValue: CInt

        @_alwaysEmitIntoClient
        public init(rawValue: CInt) { self.rawValue = rawValue }

        #if !os(Windows)
            @_alwaysEmitIntoClient
            public static var closeOnExec: DuplicateOptions { .init(rawValue: _O_CLOEXEC) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "closeOnExec")
            public static var O_CLOEXEC: DuplicateOptions { closeOnExec }

            #if !os(WASI) && !os(Linux) && !os(Android)
                @_alwaysEmitIntoClient
                public static var closeOnFork: DuplicateOptions { .init(rawValue: _O_CLOFORK) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "closeOnFork")
                public static var O_CLOFORK: DuplicateOptions { closeOnFork }
            #endif
        #endif
    }
}

#if !os(Windows)
    @available(System 0.0.1, *)
    extension CInt {
        @inlinable internal init(_ brand: FileDescriptor.DuplicateOptions) { self = brand.rawValue }
    }
#endif
