// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.2, *)
extension FilePath {

    @available(System 0.0.2, *)
    public struct Component: Sendable {
        internal var _path: FilePath
        internal var _range: Range<SystemString.Index>

        internal init<RE: RangeExpression>(_ path: FilePath, _ range: RE)
        where RE.Bound == SystemString.Index {
            self._path = path
            self._range = range.relative(to: path._storage)
            precondition(!self._range.isEmpty, "FilePath components cannot be empty")
            self._invariantCheck()
        }
    }
}

@available(System 0.0.2, *)
extension FilePath.Component {

    public var kind: Kind {
        if _path._isCurrentDirectory(_range) { return .currentDirectory }
        if _path._isParentDirectory(_range) { return .parentDirectory }
        return .regular
    }
}

@available(System 0.0.2, *)
extension FilePath.Component: _PathSlice {
}

@available(System 0.0.2, *)
extension FilePath.Component {
    internal func _extensionIndex() -> SystemString.Index? {
        guard kind == .regular,
            let idx = _slice.lastIndex(of: .dot),
            idx != _slice.startIndex
        else { return nil }

        return idx
    }

    internal func _extensionRange() -> Range<SystemString.Index>? {
        guard let idx = _extensionIndex() else { return nil }
        return _slice.index(after: idx)..<_slice.endIndex
    }

    internal func _stemRange() -> Range<SystemString.Index> {
        _slice.startIndex..<(_extensionIndex() ?? _slice.endIndex)
    }
}

@available(System 0.0.2, *)
extension FilePath.Component {
    internal init?(_ str: SystemString) {
        let path = FilePath(str)
        guard path.root == nil, path.components.count == 1, let component = path.components.first else {
            return nil
        }
        self = component
        self._invariantCheck()
    }
}

@available(System 0.0.2, *)
extension FilePath.Component {
    internal func _invariantCheck() {
        #if DEBUG
            precondition(!_slice.isEmpty)
            precondition(_slice.last != .null)
            precondition(_slice.allSatisfy { !isSeparator($0) })
            precondition(_path._relativeStart <= _slice.startIndex)
        #endif
    }
}
