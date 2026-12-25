// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift System open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

#if !os(Windows)
    @frozen
    @available(System 1.7.0, *)
    public struct Inode: RawRepresentable, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.Inode

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.Inode) { self.rawValue = rawValue }

        @_alwaysEmitIntoClient
        public init(_ rawValue: CInterop.Inode) { self.rawValue = rawValue }
    }
#endif

#if !os(Windows)
    @available(System 1.7.0, *)
    extension CInterop.Inode {
        @inlinable internal init(_ brand: Inode) { self = brand.rawValue }
    }
#endif
