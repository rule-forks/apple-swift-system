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
public struct FileDescriptor: RawRepresentable, Hashable, Codable {
    @_alwaysEmitIntoClient
    public let rawValue: CInt

    @_alwaysEmitIntoClient
    public init(rawValue: CInt) { self.rawValue = rawValue }
}

@available(System 0.0.1, *)
extension FileDescriptor {
    @_alwaysEmitIntoClient
    public static var standardInput: FileDescriptor { .init(rawValue: 0) }

    @_alwaysEmitIntoClient
    public static var standardOutput: FileDescriptor { .init(rawValue: 1) }

    @_alwaysEmitIntoClient
    public static var standardError: FileDescriptor { .init(rawValue: 2) }
}

@available(System 0.0.1, *)
extension CInt {
    @inlinable internal init(_ brand: FileDescriptor) { self = brand.rawValue }
}
