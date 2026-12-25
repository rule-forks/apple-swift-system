// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.1, *)
public struct FilePath: Sendable {
    internal var _storage: SystemString

    public init() {
        self._storage = SystemString()
        _invariantCheck()
    }

    internal init(_ str: SystemString) {
        self._storage = str
        self._normalizeSeparators()
        _invariantCheck()
    }
}

@available(System 0.0.1, *)
extension FilePath {
    public var length: Int { _storage.length }
}

@available(System 0.0.1, *)
extension FilePath: Hashable {}

@available(System 0.0.1, *)
extension FilePath: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self._storage = try container.decode(SystemString.self, forKey: ._storage)
        guard _invariantsSatisfied() else {
            throw DecodingError.dataCorruptedError(
                forKey: ._storage,
                in: container,
                debugDescription:
                    "Encoding does not satisfy the invariants of FilePath"
            )
        }
    }
}
