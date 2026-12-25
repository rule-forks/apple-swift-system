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
    public struct AccessMode: RawRepresentable, Sendable, Hashable, Codable {
        @_alwaysEmitIntoClient
        public var rawValue: CInt

        @_alwaysEmitIntoClient
        public init(rawValue: CInt) { self.rawValue = rawValue }
    }
}

@available(System 0.0.1, *)
extension FileDescriptor.AccessMode: CustomStringConvertible, CustomDebugStringConvertible {
    @inline(never)
    public var description: String {
        switch self {
        case .readOnly: return "readOnly"
        case .writeOnly: return "writeOnly"
        case .readWrite: return "readWrite"
        default: return "\(Self.self)(rawValue: \(self.rawValue))"
        }
    }

    public var debugDescription: String { self.description }
}

@available(System 0.0.1, *)
extension FileDescriptor.AccessMode {

    @_alwaysEmitIntoClient
    public static var readOnly: FileDescriptor.AccessMode { FileDescriptor.AccessMode(rawValue: _O_RDONLY) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "readOnly")
    public static var O_RDONLY: FileDescriptor.AccessMode { readOnly }

    @_alwaysEmitIntoClient
    public static var writeOnly: FileDescriptor.AccessMode { FileDescriptor.AccessMode(rawValue: _O_WRONLY) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "writeOnly")
    public static var O_WRONLY: FileDescriptor.AccessMode { writeOnly }

    @_alwaysEmitIntoClient
    public static var readWrite: FileDescriptor.AccessMode { FileDescriptor.AccessMode(rawValue: _O_RDWR) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "readWrite")
    public static var O_RDWR: FileDescriptor.AccessMode { readWrite }
}

@available(System 0.0.1, *)
extension CInt {
    @inlinable internal init(_ brand: FileDescriptor.AccessMode) { self = brand.rawValue }
}
