// This source file is part of the Swift System open source project
//
// Copyright (c) 2021 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

extension Array where Element == String {
    internal typealias CStr = UnsafePointer<CChar>?

    internal func _withCStringArray<R>(
        _ body: (UnsafeBufferPointer<UnsafePointer<CChar>?>) throws -> R
    ) rethrows -> R {
        if self.count == 0 {
            let p: CStr = nil
            return try Swift.withUnsafePointer(to: p) { array in
                unsafe try body(UnsafeBufferPointer(start: array, count: 0))
            }
        }
        #if SYSTEM_OS_BUILD
            if self.count == 1, self[0]._guts._isLargeZeroTerminatedContiguousUTF8 {
                guard let start = self[0]._guts._largeContiguousUTF8CodeUnits.baseAddress else { preconditionFailure("a contiguous string has a base address") }
                var p: (CStr, CStr) = (
                    UnsafeRawPointer(start).assumingMemoryBound(to: CChar.self),
                    nil
                )
                return try Swift.withUnsafeBytes(of: &p) { buffer in
                    guard let bound = buffer.baseAddress?.assumingMemoryBound(to: CStr.self) else { preconditionFailure("a tuple has bytes") }
                    let start = bound
                    return try body(UnsafeBufferPointer(start: start, count: 1))
                }
            }
        #endif
        return unsafe try _withStackBuffer(
            capacity: (self.count + 1) * MemoryLayout<CStr>.stride
        ) { array in
            let array = unsafe array.bindMemory(to: CStr.self)
            let bytes = self.reduce(into: 0) { count, string in
                #if SYSTEM_OS_BUILD
                    if string._guts._isLargeZeroTerminatedContiguousUTF8 { return }
                #endif
                count += string.utf8.count + 1
            }
            #if SYSTEM_OS_BUILD
                if bytes == 0 {
                    for i in self.indices {
                        let string = self[i]
                        precondition(string._guts._isLargeZeroTerminatedContiguousUTF8)
                        guard let address = string._guts._largeContiguousUTF8CodeUnits.baseAddress else { preconditionFailure("a contiguous string has a base address") }
                        array[i] = UnsafeRawPointer(address).assumingMemoryBound(to: CChar.self)
                    }
                    array[self.count] = nil
                    return try body(UnsafeBufferPointer(rebasing: array.dropLast()))
                }
            #endif
            return unsafe try _withStackBuffer(capacity: bytes) { chars in
                var chars = unsafe chars
                for i in self.indices {
                    let (cstr, scratchUsed) = unsafe self[i]._getCStr(with: chars)
                    unsafe array[i] = unsafe cstr.assumingMemoryBound(to: CChar.self)
                    unsafe chars = unsafe .init(rebasing: chars[scratchUsed...])
                }
                unsafe array[self.count] = nil
                return unsafe try body(UnsafeBufferPointer(rebasing: array.dropLast()))
            }
        }
    }
}

extension String {
    fileprivate func _getCStr(
        with scratch: UnsafeMutableRawBufferPointer
    ) -> (cstr: UnsafeRawPointer, scratchUsed: Int) {
        #if SYSTEM_OS_BUILD
            if _guts._isLargeZeroTerminatedContiguousUTF8 {
                guard let address = _guts._largeContiguousUTF8CodeUnits.baseAddress else { preconditionFailure("a contiguous string has a base address") }
                return (UnsafeRawPointer(address), 0)
            }
        #endif
        let r: (UnsafeRawPointer, Int)? = self.utf8.withContiguousStorageIfAvailable { source in
            precondition(source.count <= scratch.count)
            guard let start = scratch.baseAddress else { preconditionFailure("a contiguous string has a base address") }
            guard let origin = source.baseAddress else { preconditionFailure("contiguous storage has a base address") }
            unsafe start.copyMemory(from: origin, byteCount: source.count)
            unsafe start.storeBytes(of: 0, toByteOffset: source.count, as: UInt8.self)
            return (UnsafeRawPointer(start), source.count + 1)
        }
        if let r = unsafe r { return unsafe r }

        precondition(self.utf8.count <= scratch.count)
        var c = 0
        for byte in self.utf8 {
            unsafe scratch[c] = byte
            c += 1
        }
        unsafe scratch[c] = 0
        c += 1
        guard let base = scratch.baseAddress else { preconditionFailure("the scratch buffer has a base address") }
        return (UnsafeRawPointer(base), c)
    }
}
