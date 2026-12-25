// This source file is part of the Swift System open source project
//
// Copyright (c) 2021 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

extension String {
    internal init(
        _unsafeUninitializedCapacity capacity: Int,
        initializingUTF8With body: (UnsafeMutableBufferPointer<UInt8>) throws -> Int
    ) rethrows {
        if #available(macOS 11, iOS 14.0, watchOS 7.0, tvOS 14.0, *) {
            self = try String(
                unsafeUninitializedCapacity: capacity,
                initializingUTF8With: body
            )
            return
        }

        let array = unsafe try Array<UInt8>(
            unsafeUninitializedCapacity: capacity
        ) { buffer, count in
            count = unsafe try body(buffer)
        }
        self = String(decoding: array, as: UTF8.self)
    }
}
