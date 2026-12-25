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
    public struct DeviceID: RawRepresentable, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.DeviceID

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.DeviceID) { self.rawValue = rawValue }

        @_alwaysEmitIntoClient
        public init(_ rawValue: CInterop.DeviceID) { self.rawValue = rawValue }
    }
#endif

#if !os(Windows)
    @available(System 1.7.0, *)
    extension CInterop.DeviceID {
        @inlinable internal init(_ brand: DeviceID) { self = brand.rawValue }
    }
#endif
