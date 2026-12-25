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
    @available(System 0.0.1, *)
    public struct SeekOrigin: RawRepresentable, Sendable, Hashable, Codable {
        @_alwaysEmitIntoClient
        public var rawValue: CInt

        @_alwaysEmitIntoClient
        public init(rawValue: CInt) { self.rawValue = rawValue }

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var nextHole: SeekOrigin { SeekOrigin(rawValue: _SEEK_HOLE) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "nextHole")
            public static var SEEK_HOLE: SeekOrigin { nextHole }

            @_alwaysEmitIntoClient
            public static var nextData: SeekOrigin { SeekOrigin(rawValue: _SEEK_DATA) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "nextData")
            public static var SEEK_DATA: SeekOrigin { nextData }
        #endif
    }
}

@available(System 0.0.1, *)
extension FileDescriptor.SeekOrigin: CustomStringConvertible, CustomDebugStringConvertible {
    @inline(never)
    public var description: String {
        switch self {
        case .start: return "start"
        case .current: return "current"
        case .end: return "end"

        #if SYSTEM_PACKAGE_DARWIN
            case .nextHole: return "nextHole"
            case .nextData: return "nextData"
        #endif

        default: return "\(Self.self)(rawValue: \(self.rawValue))"
        }
    }

    public var debugDescription: String { self.description }
}

@available(System 0.0.1, *)
extension FileDescriptor.SeekOrigin {

    @_alwaysEmitIntoClient
    public static var start: FileDescriptor.SeekOrigin { FileDescriptor.SeekOrigin(rawValue: _SEEK_SET) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "start")
    public static var SEEK_SET: FileDescriptor.SeekOrigin { start }

    @_alwaysEmitIntoClient
    public static var current: FileDescriptor.SeekOrigin { FileDescriptor.SeekOrigin(rawValue: _SEEK_CUR) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "current")
    public static var SEEK_CUR: FileDescriptor.SeekOrigin { current }

    @_alwaysEmitIntoClient
    public static var end: FileDescriptor.SeekOrigin { FileDescriptor.SeekOrigin(rawValue: _SEEK_END) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "end")
    public static var SEEK_END: FileDescriptor.SeekOrigin { end }
}

@available(System 0.0.1, *)
extension CInt {
    @inlinable internal init(_ brand: FileDescriptor.SeekOrigin) { self = brand.rawValue }
}
