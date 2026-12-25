// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.1, *)
extension FileDescriptor {
    public func closeAfter<R>(_ body: () throws -> R) throws -> R {
        let result: R
        do {
            result = try body()
        } catch {
            _ = try? self.close()
            throw error
        }
        try self.close()
        return result
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public func writeAll<S: Swift.Sequence>(
        _ sequence: S
    ) throws -> Int where S.Element == UInt8 {
        return try _writeAll(sequence).get()
    }

    @usableFromInline
    internal func _writeAll<S: Swift.Sequence>(
        _ sequence: S
    ) -> Result<Int, Errno> where S.Element == UInt8 {
        unsafe sequence._withRawBufferPointer { buffer in
            var idx = 0
            while idx < buffer.count {
                switch unsafe _write(
                    UnsafeRawBufferPointer(rebasing: buffer[idx...]),
                    retryOnInterrupt: true
                ) {
                case .success(let numBytes): idx += numBytes
                case .failure(let err): return .failure(err)
                }
            }
            assert(idx == buffer.count)
            return .success(buffer.count)
        }
    }

    @_alwaysEmitIntoClient
    @discardableResult
    public func writeAll<S: Swift.Sequence>(
        toAbsoluteOffset offset: Int64,
        _ sequence: S
    ) throws -> Int where S.Element == UInt8 {
        try _writeAll(toAbsoluteOffset: offset, sequence).get()
    }

    @usableFromInline
    internal func _writeAll<S: Swift.Sequence>(
        toAbsoluteOffset offset: Int64,
        _ sequence: S
    ) -> Result<Int, Errno> where S.Element == UInt8 {
        unsafe sequence._withRawBufferPointer { buffer in
            var idx = 0
            while idx < buffer.count {
                switch unsafe _write(
                    toAbsoluteOffset: offset + Int64(idx),
                    UnsafeRawBufferPointer(rebasing: buffer[idx...]),
                    retryOnInterrupt: true
                ) {
                case .success(let numBytes): idx += numBytes
                case .failure(let err): return .failure(err)
                }
            }
            assert(idx == buffer.count)
            return .success(buffer.count)
        }
    }
}
