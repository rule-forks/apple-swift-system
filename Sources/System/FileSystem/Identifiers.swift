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
    public struct UserID: RawRepresentable, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.UserID

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.UserID) { self.rawValue = rawValue }

        @_alwaysEmitIntoClient
        public init(_ rawValue: CInterop.UserID) { self.rawValue = rawValue }
    }
#endif

#if !os(Windows)
    @available(System 1.7.0, *)
    extension CInterop.UserID {
        @inlinable internal init(_ brand: UserID) { self = brand.rawValue }
    }
#endif
