// This source file is part of the Swift System open source project
//
// Copyright (c) 2021 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

extension _RawBuffer {
    internal class Storage: ManagedBuffer<Int, UInt8> {
        internal static func create(minimumCapacity: Int) -> Storage {
            let buffer = Storage.create(
                minimumCapacity: minimumCapacity,
                makingHeaderWith: {
                    #if os(OpenBSD)
                        minimumCapacity
                    #else
                        $0.capacity
                    #endif
                }
            )
            return unsafe unsafeDowncast(buffer, to: Storage.self)
        }
    }
}
