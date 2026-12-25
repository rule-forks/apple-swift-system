// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2021 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.1, *)
private func valueOrErrno<I: FixedWidthInteger>(
    _ i: I
) -> Result<I, Errno> {
    i == -1 ? .failure(Errno.current) : .success(i)
}

@available(System 0.0.1, *)
private func nothingOrErrno<I: FixedWidthInteger>(
    _ i: I
) -> Result<(), Errno> {
    valueOrErrno(i).map { _ in () }
}

@available(System 0.0.1, *)
internal func valueOrErrno<I: FixedWidthInteger>(
    retryOnInterrupt: Bool,
    _ f: () -> I
) -> Result<I, Errno> {
    repeat {
        switch valueOrErrno(f()) {
        case .success(let r): return .success(r)

        case .failure(let err):
            guard retryOnInterrupt && err == .interrupted else {
                return .failure(err)
            }
        }
    } while true
}

@available(System 0.0.1, *)
internal func nothingOrErrno<I: FixedWidthInteger>(
    retryOnInterrupt: Bool,
    _ f: () -> I
) -> Result<(), Errno> {
    valueOrErrno(retryOnInterrupt: retryOnInterrupt, f).map { _ in () }
}

internal func _debugPrecondition(
    _ condition: @autoclosure () -> Bool,
    _ message: StaticString = StaticString(),
    file: StaticString = #file,
    line: UInt = #line
) {
    if _slowPath(_isDebugAssertConfiguration()) {
        precondition(
            condition(),
            String(describing: message),
            file: file,
            line: line
        )
    }
}

extension OpaquePointer {
    internal var _isNULL: Bool {
        unsafe OpaquePointer(bitPattern: Int(bitPattern: self)) == nil
    }
}

extension Sequence {
    internal func _withRawBufferPointer<R>(
        _ body: (UnsafeRawBufferPointer) throws -> R
    ) rethrows -> R {
        guard
            let result = try self.withContiguousStorageIfAvailable({
                unsafe try body(UnsafeRawBufferPointer($0))
            })
        else {
            return try Array(self).withUnsafeBytes(body)
        }
        return result
    }
}

extension OptionSet {
    @inline(never)
    internal func _buildDescription(
        _ descriptions: [(Element, StaticString)]
    ) -> String {
        var copy = self
        var result = "["

        for (option, name) in descriptions {
            if _slowPath(copy.contains(option)) {
                result += name.description
                copy.remove(option)
                if !copy.isEmpty { result += ", " }
            }
        }

        if _slowPath(!copy.isEmpty) {
            result += "\(Self.self)(rawValue: \(copy.rawValue))"
        }
        result += "]"
        return result
    }
}

internal func _dropCommonPrefix<C: Swift.Collection>(
    _ lhs: C,
    _ rhs: C
) -> (C.SubSequence, C.SubSequence)
where C.Element: Equatable {
    var (lhs, rhs) = (lhs[...], rhs[...])
    while lhs.first != nil && lhs.first == rhs.first {
        lhs.removeFirst()
        rhs.removeFirst()
    }
    return (lhs, rhs)
}

extension MutableCollection where Element: Equatable {
    mutating func _replaceAll(_ e: Element, with new: Element) {
        for idx in self.indices {
            if self[idx] == e { self[idx] = new }
        }
    }
}

internal func _withOptionalUnsafePointerOrNull<T, R>(
    to value: T?,
    _ body: (UnsafePointer<T>?) throws -> R
) rethrows -> R {
    guard let value else {
        return try body(nil)
    }
    return try withUnsafePointer(to: value, body)
}

internal func _withStackBuffer<R>(
    capacity: Int,
    _ body: (UnsafeMutableRawBufferPointer) throws -> R
) rethrows -> R {
    typealias StackStorage = (
        UInt64, UInt64, UInt64, UInt64,
        UInt64, UInt64, UInt64, UInt64,
        UInt64, UInt64, UInt64, UInt64,
        UInt64, UInt64, UInt64, UInt64
    )
    guard capacity > MemoryLayout<StackStorage>.size else {
        var storage: StackStorage = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        return try withUnsafeMutableBytes(of: &storage) { buffer in
            unsafe try body(.init(rebasing: buffer[..<capacity]))
        }
    }
    var buffer = _RawBuffer(minimumCapacity: capacity)
    return unsafe try buffer.withUnsafeMutableBytes { buffer in
        unsafe try body(.init(rebasing: buffer[..<capacity]))
    }
}
