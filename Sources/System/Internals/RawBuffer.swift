// This source file is part of the Swift System open source project
//
// Copyright (c) 2021 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

internal struct _RawBuffer {
    internal var _storage: Storage?

    internal init() {
        self._storage = nil
    }

    internal init(minimumCapacity: Int) {
        if minimumCapacity > 0 {
            self._storage = Storage.create(minimumCapacity: minimumCapacity)
        } else {
            self._storage = nil
        }
    }
}

extension _RawBuffer {
    internal var capacity: Int {
        _storage?.header ?? 0
    }

    internal mutating func ensureUnique() {
        guard _storage != nil else { return }
        let unique = isKnownUniquelyReferenced(&_storage)
        if !unique {
            _storage = _copy(capacity: capacity)
        }
    }

    internal func _grow(desired: Int) -> Int {
        let next = Int(1.75 * Double(self.capacity))
        return Swift.max(next, desired)
    }

    internal mutating func ensureUnique(capacity: Int) {
        let unique = isKnownUniquelyReferenced(&_storage)
        if !unique || self.capacity < capacity {
            _storage = _copy(capacity: _grow(desired: capacity))
        }
    }

    internal func withUnsafeBytes<R>(
        _ body: (UnsafeRawBufferPointer) throws -> R
    ) rethrows -> R {
        guard let storage = _storage else {
            return unsafe try body(UnsafeRawBufferPointer(start: nil, count: 0))
        }
        return unsafe try storage.withUnsafeMutablePointers { count, bytes in
            let buffer = unsafe UnsafeRawBufferPointer(start: bytes, count: count.pointee)
            return unsafe try body(buffer)
        }
    }

    internal mutating func withUnsafeMutableBytes<R>(
        _ body: (UnsafeMutableRawBufferPointer) throws -> R
    ) rethrows -> R {
        guard _storage != nil else {
            return unsafe try body(UnsafeMutableRawBufferPointer(start: nil, count: 0))
        }
        ensureUnique()
        guard let storage = _storage else { preconditionFailure("unique storage exists after ensureUnique") }
        return unsafe try storage.withUnsafeMutablePointers { count, bytes in
            let buffer = unsafe UnsafeMutableRawBufferPointer(start: bytes, count: count.pointee)
            return unsafe try body(buffer)
        }
    }
}

extension _RawBuffer {

    internal func _copy(capacity: Int) -> Storage {
        let copy = Storage.create(minimumCapacity: capacity)
        unsafe copy.withUnsafeMutablePointers { dstlen, dst in
            unsafe self.withUnsafeBytes { src in
                guard src.count > 0, let base = src.baseAddress else { return }
                unsafe assert(src.count <= dstlen.pointee)
                unsafe UnsafeMutableRawPointer(dst)
                    .copyMemory(
                        from: base,
                        byteCount: Swift.min(src.count, dstlen.pointee)
                    )
            }
        }
        return copy
    }
}
