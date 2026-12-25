// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed for rule.codes: the root and the components are found by the path
// package of rule.codes.

internal import Ordinal
internal import Path

private var genericSeparator: SystemChar { .slash }

internal var platformSeparator: SystemChar {
    _windowsPaths ? .backslash : genericSeparator
}

internal func isSeparator(_ c: SystemChar) -> Bool {
    c == platformSeparator
}

internal func isPrenormalSeparator(_ c: SystemChar) -> Bool {
    c == genericSeparator || c == platformSeparator
}

extension SystemString {
    fileprivate func _hasTrailingSeparator() -> Bool {
        guard _relativePathStart != endIndex else { return false }
        assert(!isEmpty)

        guard let last else { return false }
        return isSeparator(last)
    }

    internal mutating func _removeTrailingSeparator() {
        if _hasTrailingSeparator() {
            self.removeLast()
            assert(!_hasTrailingSeparator())
        }
    }

    internal mutating func _normalizeSeparators() {
        guard !isEmpty else { return }
        var (writeIdx, readIdx) = (startIndex, startIndex)

        if _windowsPaths {
            self._replaceAll(genericSeparator, with: platformSeparator)

            readIdx = _prenormalizeWindowsRoots()
            writeIdx = readIdx

            while readIdx < endIndex && isSeparator(self[readIdx]) {
                self.formIndex(after: &readIdx)
            }
        } else {
            assert(genericSeparator == platformSeparator)
        }

        while readIdx < endIndex {
            assert(writeIdx <= readIdx)

            let wasSeparator = isSeparator(self[readIdx])
            self.swapAt(writeIdx, readIdx)
            self.formIndex(after: &writeIdx)
            self.formIndex(after: &readIdx)

            while wasSeparator, readIdx < endIndex, isSeparator(self[readIdx]) {
                self.formIndex(after: &readIdx)
            }
        }
        self.removeLast(self.distance(from: writeIdx, to: readIdx))
        self._removeTrailingSeparator()
    }
}

@available(System 0.0.1, *)
extension FilePath {
    internal mutating func _removeTrailingSeparator() {
        _storage._removeTrailingSeparator()
    }

    internal mutating func _normalizeSeparators() {
        _storage._normalizeSeparators()
    }

    internal mutating func _normalizeSpecialDirectories() {
        guard !isLexicallyNormal else { return }
        defer { assert(isLexicallyNormal) }

        let relStart = _relativeStart
        let hasRoot = relStart != _storage.startIndex
        let count = _storage.count
        let separator = platformSeparator
        var result = [SystemChar](repeating: .null, count: count + 1)
        var position = count

        _storage._withUnits { units in
            let layout = Path.Layout(
                rootless: units.extracting(relStart..<count),
                style: _pathStyle
            )
            var walk = layout.resolvedWalk
            while let component = walk.component(in: layout) {
                let range = relStart + Int(bitPattern: component.lowerBound)..<relStart + Int(bitPattern: component.upperBound)
                if hasRoot && _isParent(units, range) { break }
                if position != count {
                    position -= 1
                    result[position] = separator
                }
                for index in range.reversed() {
                    position -= 1
                    result[position] = _storage[index]
                }
            }
        }

        result.removeSubrange(relStart..<position)
        for index in 0..<relStart { result[index] = _storage[index] }
        _storage = SystemString(nullTerminated: result)
        _removeTrailingSeparator()
    }
}

extension SystemString {
    internal var _relativePathStart: Index {
        guard let first else { return startIndex }
        if _windowsPaths { return _withLayout { _rootLength($0) } }
        return isSeparator(first) ? index(after: startIndex) : startIndex
    }
}

@available(System 0.0.1, *)
extension FilePath {
    internal var _relativeStart: SystemString.Index {
        _storage._relativePathStart
    }
    internal var _hasRoot: Bool {
        _relativeStart != _storage.startIndex
    }
}

@available(System 0.0.1, *)
extension FilePath {
    internal typealias _Index = SystemString.Index

    internal func _parseComponent(
        startingAt i: _Index
    ) -> (componentEnd: _Index, nextStart: _Index) {
        assert(i < _storage.endIndex)
        let count = _storage.count
        return _storage._withLayout { layout in
            if i == 0 {
                let relativeStart = _storage._rootLength(layout)
                if relativeStart != 0 {
                    return (relativeStart, relativeStart)
                }
            }
            let relative = Path.Layout(
                rootless: layout.units.extracting(i..<count),
                style: layout.style
            )
            guard let component = relative.component(from: 0) else {
                return (count, count)
            }
            let end = i + Int(bitPattern: component.upperBound)
            return (end, end == count ? count : end + 1)
        }
    }

    internal func _parseComponent(
        priorTo i: _Index
    ) -> Range<_Index> {
        precondition(i > _storage.startIndex)
        return _storage._withLayout { layout in
            let relStart = _storage._rootLength(layout)
            if i == relStart { return _storage.startIndex..<relStart }
            assert(i > relStart)

            let relative = Path.Layout(
                rootless: layout.units.extracting(relStart..<i),
                style: layout.style
            )
            guard
                let component = relative.component(
                    before: Ordinal(UInt(i - relStart))
                )
            else { return relStart..<relStart }
            return relStart + Int(bitPattern: component.lowerBound)..<relStart + Int(bitPattern: component.upperBound)
        }
    }

    internal func _isCurrentDirectory(_ component: Range<_Index>) -> Bool {
        _storage[component].elementsEqual([.dot])
    }

    internal func _isParentDirectory(_ component: Range<_Index>) -> Bool {
        _storage[component].elementsEqual([.dot, .dot])
    }

    internal func _isSpecialDirectory(_ component: Range<_Index>) -> Bool {
        _isCurrentDirectory(component) || _isParentDirectory(component)
    }
}

@available(System 0.0.2, *)
extension FilePath.ComponentView {
    internal var _relativeStart: SystemString.Index {
        _path._relativeStart
    }
}

@available(System 0.0.2, *)
extension FilePath.Root {
    internal var isAbsolute: Bool {
        assert(FilePath(SystemString(self._slice)).root == self, "not a root")

        guard _windowsPaths else { return true }

        let slice = self._slice
        guard slice.count < 3 else { return true }
        assert(
            (slice.count == 1 && slice.first == .backslash) || (slice.count == 2 && slice.last == .colon)
        )
        return false
    }
}

@available(System 0.0.1, *)
extension FilePath {
    internal var _portableDescription: String {
        guard _windowsPaths else { return description }
        let utf8 = description.utf8.map { $0 == UInt8(ascii: #"\"#) ? UInt8(ascii: "/") : $0 }
        return String(decoding: utf8, as: UTF8.self)
    }
}

@inline(__always)
internal var _windowsPaths: Bool {
    if let forceWindowsPaths {
        return forceWindowsPaths
    }
    #if os(Windows)
        return true
    #else
        return false
    #endif
}

@available(System 0.0.1, *)
extension FilePath {
    internal var _needsSeparatorForAppend: Bool {
        guard let last = _storage.last, !isSeparator(last) else { return false }

        if _windowsPaths && _relativeStart == _storage.endIndex {
            return false
        }

        return true
    }

    internal mutating func _append(unchecked content: Slice<SystemString>) {
        assert(FilePath(SystemString(content)).root == nil)
        if content.isEmpty { return }
        if _needsSeparatorForAppend {
            _storage.append(platformSeparator)
        }
        _storage.append(contentsOf: content)
    }
}

@available(System 0.0.1, *)
extension FilePath {
    internal func _invariantsSatisfied() -> Bool {
        var normal = self
        normal._normalizeSeparators()
        guard self == normal else { return false }
        guard !self._storage._hasTrailingSeparator() else { return false }
        guard _hasRoot == (self.root != nil) else { return false }
        return true
    }

    internal func _invariantCheck() {
        #if DEBUG
            precondition(_invariantsSatisfied())
        #endif
    }
}
