// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed for rule.codes: prefixes, suffixes and normal form are read by the
// path package of rule.codes.

internal import Ordinal
internal import Path

@available(System 0.0.2, *)
extension FilePath {
    public var isAbsolute: Bool {
        self.root?.isAbsolute ?? false
    }

    public var isRelative: Bool { !isAbsolute }

    public func starts(with other: FilePath) -> Bool {
        guard !other.isEmpty else { return true }
        return _endOfPrefix(other) != nil
    }

    public func ends(with other: FilePath) -> Bool {
        if other._hasRoot {
            return self == other
        }

        let start = _relativeStart
        return _storage._withUnits { mine in
            other._storage._withUnits { theirs in
                let whole = Path.Layout(
                    rootless: mine.extracting(start..<mine.count),
                    style: _pathStyle
                )
                let suffix = Path.Layout(rootless: theirs, style: whole.style)
                var position = Ordinal(UInt(whole.units.count))
                var otherPosition = Ordinal(UInt(suffix.units.count))
                while let expected = suffix.component(before: otherPosition) {
                    guard let component = whole.component(before: position),
                        _equal(whole.units, component, suffix.units, expected)
                    else { return false }
                    position = component.lowerBound
                    otherPosition = expected.lowerBound
                }
                return true
            }
        }
    }

    public var isEmpty: Bool { _storage.isEmpty }
}

@available(System 0.0.2, *)
extension FilePath {
    public var root: FilePath.Root? {
        get {
            guard _hasRoot else { return nil }
            return Root(self, rootEnd: _relativeStart)
        }
        set {
            defer { _invariantCheck() }
            guard let r = newValue else {
                _storage.removeSubrange(..<_relativeStart)
                return
            }
            _storage.replaceSubrange(..<_relativeStart, with: r._slice)
        }
    }

    public __consuming func removingRoot() -> FilePath {
        var copy = self
        copy.root = nil
        return copy
    }
}

@available(System 0.0.2, *)
extension FilePath {
    public var lastComponent: Component? { components.last }

    public __consuming func removingLastComponent() -> FilePath {
        var copy = self
        copy.removeLastComponent()
        return copy
    }

    @discardableResult
    public mutating func removeLastComponent() -> Bool {
        defer { _invariantCheck() }
        guard let lastRel = lastComponent else { return false }
        _storage.removeSubrange(lastRel._slice.indices)
        _removeTrailingSeparator()
        return true
    }
}

@available(System 0.0.2, *)
extension FilePath.Component {
    public var `extension`: String? {
        guard let range = _extensionRange() else { return nil }
        return _slice[range].string
    }

    public var stem: String {
        _slice[_stemRange()].string
    }
}

@available(System 0.0.2, *)
extension FilePath {

    public var `extension`: String? {
        get { lastComponent?.extension }
        set {
            defer { _invariantCheck() }
            guard let base = lastComponent, base.kind == .regular else { return }

            let suffix: SystemString
            if let ext = newValue {
                suffix = _makeExtension(ext)
            } else {
                suffix = SystemString()
            }

            let extRange = (base._extensionIndex() ?? base._slice.endIndex)..<base._slice.endIndex

            _storage.replaceSubrange(extRange, with: suffix)
        }
    }

    public var stem: String? { lastComponent?.stem }

}

@available(System 0.0.2, *)
extension FilePath {
    public var isLexicallyNormal: Bool {
        let start = _relativeStart
        return _storage._withUnits { units in
            let relative = Path.Layout(
                rootless: units.extracting(start..<units.count),
                style: _pathStyle
            )
            var leading = start == 0
            var position: Ordinal = 0
            while let component = relative.component(from: position) {
                position = component.upperBound
                let range = Int(bitPattern: component.lowerBound)..<Int(bitPattern: component.upperBound)
                if _isCurrent(relative.units, range) { return false }
                if _isParent(relative.units, range) {
                    if !leading { return false }
                } else {
                    leading = false
                }
            }
            return true
        }
    }

    public mutating func lexicallyNormalize() {
        defer { _invariantCheck() }
        _normalizeSpecialDirectories()
    }

    public __consuming func lexicallyNormalized() -> FilePath {
        var copy = self
        copy.lexicallyNormalize()
        return copy
    }

    public __consuming func lexicallyResolving(
        _ subpath: __owned FilePath
    ) -> FilePath? {
        let subpath = subpath.removingRoot().lexicallyNormalized()
        guard !subpath.isEmpty else { return self }
        guard subpath.components.first?.kind != .parentDirectory else {
            return nil
        }
        return self.appending(subpath.components)
    }
}

@available(System 0.0.2, *)
extension FilePath {
    public mutating func removePrefix(_ prefix: FilePath) -> Bool {
        defer { _invariantCheck() }
        guard let end = _endOfPrefix(prefix) else { return false }
        self._storage.removeSubrange(..<end)
        return true
    }

    private func _endOfPrefix(_ prefix: FilePath) -> SystemString.Index? {
        let start = _relativeStart
        let prefixStart = prefix._relativeStart
        return _storage._withUnits { mine in
            prefix._storage._withUnits { theirs in
                guard start == prefixStart else { return nil }
                for index in 0..<start where mine[index] != theirs[index] {
                    return nil
                }
                let whole = Path.Layout(
                    rootless: mine.extracting(start..<mine.count),
                    style: _pathStyle
                )
                let other = Path.Layout(
                    rootless: theirs.extracting(start..<theirs.count),
                    style: whole.style
                )
                var position: Ordinal = 0
                var otherPosition: Ordinal = 0
                while let expected = other.component(from: otherPosition) {
                    guard let component = whole.component(from: position),
                        _equal(whole.units, component, other.units, expected)
                    else { return nil }
                    position = component.upperBound
                    otherPosition = expected.upperBound
                }
                guard let next = whole.component(from: position) else {
                    return mine.count
                }
                return start + Int(bitPattern: next.lowerBound)
            }
        }
    }

    public mutating func append(_ component: __owned FilePath.Component) {
        defer { _invariantCheck() }
        _append(unchecked: component._slice)
    }

    public mutating func append<C: Collection>(
        _ components: __owned C
    ) where C.Element == FilePath.Component {
        defer { _invariantCheck() }
        for c in components {
            _append(unchecked: c._slice)
        }
    }

    public mutating func append(_ other: __owned String) {
        defer { _invariantCheck() }
        guard !other.utf8.isEmpty else { return }
        guard !isEmpty else {
            self = FilePath(other)
            return
        }
        let otherPath = FilePath(other)
        _append(unchecked: otherPath._storage[otherPath._relativeStart...])
    }

    public __consuming func appending(_ other: __owned Component) -> FilePath {
        var copy = self
        copy.append(other)
        return copy
    }

    public __consuming func appending<C: Collection>(
        _ components: __owned C
    ) -> FilePath where C.Element == FilePath.Component {
        var copy = self
        copy.append(components)
        return copy
    }

    public __consuming func appending(_ other: __owned String) -> FilePath {
        var copy = self
        copy.append(other)
        return copy
    }

    public mutating func push(_ other: __owned FilePath) {
        defer { _invariantCheck() }
        guard other.root == nil else {
            self = other
            return
        }
        _append(unchecked: other._storage[...])
    }

    public __consuming func pushing(_ other: __owned FilePath) -> FilePath {
        var copy = self
        copy.push(other)
        return copy
    }

    public mutating func removeAll(keepingCapacity: Bool = false) {
        defer { _invariantCheck() }
        _storage.removeAll(keepingCapacity: keepingCapacity)
    }

    public mutating func reserveCapacity(_ minimumCapacity: Int) {
        defer { _invariantCheck() }
        self._storage.reserveCapacity(minimumCapacity)
    }
}

@available(System 0.0.2, *)
extension FilePath {
    @available(*, unavailable, renamed: "removingLastComponent()")
    public var dirname: FilePath { removingLastComponent() }

    @available(*, unavailable, renamed: "lastComponent")
    public var basename: Component? { lastComponent }
}
