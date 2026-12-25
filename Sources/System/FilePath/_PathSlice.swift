// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

internal protocol _PathSlice: _StrSlice {
    var _path: FilePath { get }
}
extension _PathSlice {
    internal var _storage: SystemString { _path._storage }
}
