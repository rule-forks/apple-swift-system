// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// MARK: - API

@available(System 0.0.2, *)
extension FilePath {
    @available(System 0.0.2, *)
    public struct ComponentView: Sendable {
        internal var _path: FilePath
        internal var _start: SystemString.Index

        internal init(_ path: FilePath) {
            self._path = path
            self._start = path._relativeStart
            _invariantCheck()
        }
    }

    public var components: ComponentView {
        __consuming get { ComponentView(self) }
        _modify {
            let rootStr = self.root?._systemString ?? SystemString()
            var comp = ComponentView(self)
            self = FilePath()
            defer {
                self = comp._path
                if root?._slice.elementsEqual(rootStr) != true {
                    self.root = Root(rootStr)
                }
            }
            yield &comp
        }
    }
}

@available(System 0.0.2, *)
extension FilePath.ComponentView: BidirectionalCollection {
    public typealias Element = FilePath.Component

    @available(System 0.0.2, *)
    public struct Index: Sendable, Comparable, Hashable {
        internal typealias Storage = SystemString.Index

        internal var _storage: Storage

        public static func < (lhs: Self, rhs: Self) -> Bool {
            lhs._storage < rhs._storage
        }

        fileprivate init(_ idx: Storage) {
            self._storage = idx
        }
    }

    public var startIndex: Index { Index(_start) }
    public var endIndex: Index { Index(_path._storage.endIndex) }

    public func index(after i: Index) -> Index {
        return Index(_path._parseComponent(startingAt: i._storage).nextStart)
    }

    public func index(before i: Index) -> Index {
        Index(_path._parseComponent(priorTo: i._storage).lowerBound)
    }

    public subscript(position: Index) -> FilePath.Component {
        let end = _path._parseComponent(startingAt: position._storage).componentEnd
        return FilePath.Component(_path, position._storage..<end)
    }
}

@available(System 0.0.2, *)
extension FilePath.ComponentView: RangeReplaceableCollection {
    public init() {
        self.init(FilePath())
    }

    public mutating func replaceSubrange<C>(
        _ subrange: Range<Index>,
        with newElements: C
    ) where C: Collection, Self.Element == C.Element {
        defer {
            _path._invariantCheck()
            _invariantCheck()
        }
        if isEmpty {
            _path = FilePath(root: _path.root, newElements)
            return
        }
        let range = subrange.lowerBound._storage..<subrange.upperBound._storage
        if newElements.isEmpty {
            let fromEnd = subrange.upperBound == endIndex
            _path._storage.removeSubrange(range)
            if fromEnd {
                _path._removeTrailingSeparator()
            }
            return
        }

        var str = SystemString()
        let atEnd = subrange.lowerBound == endIndex
        if atEnd {
            str.append(platformSeparator)
        }
        str.appendComponents(components: newElements)
        if subrange.upperBound != endIndex {
            str.append(platformSeparator)
        }
        _path._storage.replaceSubrange(range, with: str)
    }
}

@available(System 0.0.2, *)
extension FilePath {
    public init<C: Collection>(
        root: Root?,
        _ components: C
    ) where C.Element == Component {
        var str = root?._systemString ?? SystemString()
        str.appendComponents(components: components)
        self.init(str)
    }

    public init(root: Root?, components: Component...) {
        self.init(root: root, components)
    }

    public init(root: Root?, _ components: ComponentView.SubSequence) {
        var str = root?._systemString ?? SystemString()
        let (start, end) =
            (components.startIndex._storage, components.endIndex._storage)
        str.append(contentsOf: components.base._slice[start..<end])
        self.init(str)
    }
}

@available(System 0.0.2, *)
extension FilePath.ComponentView: _PathSlice {
    internal var _range: Range<SystemString.Index> {
        _start..<_path._storage.endIndex
    }

    internal init(_ str: SystemString) {
        fatalError("TODO: consider dropping proto req")
    }
}

@available(System 0.0.2, *)
extension FilePath.ComponentView {
    internal func _invariantCheck() {
        #if DEBUG
            if isEmpty {
                precondition(_path.isEmpty == (_path.root == nil))
                return
            }

            if _path.root != nil {
                guard let first else { preconditionFailure("a rooted path that kept its components has a first one") }
                precondition(first._slice.startIndex > _path._storage.startIndex)
                precondition(first._slice.startIndex == _path._relativeStart)
            }

            self.forEach { $0._invariantCheck() }

            if let base = last {
                precondition(base._slice.endIndex == _path._storage.endIndex)
            }

            precondition(FilePath(root: _path.root, self) == _path)
        #endif
    }
}
