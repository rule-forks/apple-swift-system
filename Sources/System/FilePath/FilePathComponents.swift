// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// MARK: - API

@available(System 0.0.2, *)
extension FilePath {
    @available(System 0.0.2, *)
    public struct Root: Sendable {
        internal var _path: FilePath
        internal var _rootEnd: SystemString.Index

        internal init(_ path: FilePath, rootEnd: SystemString.Index) {
            self._path = path
            self._rootEnd = rootEnd
            _invariantCheck()
        }
    }
}

@available(System 0.0.2, *)
extension FilePath.Root {
}

extension SystemString {
    internal mutating func appendComponents<C: Swift.Collection>(
        components: C
    ) where C.Element == FilePath.Component {

        defer {
            _removeTrailingSeparator()
            FilePath(self)._invariantCheck()
        }

        for idx in components.indices {
            let component = components[idx]
            unsafe component._withSystemChars { unsafe self.append(contentsOf: $0) }
            self.append(platformSeparator)
        }
    }
}
@available(System 0.0.2, *)
extension FilePath.Root: _PathSlice {
    internal var _range: Range<SystemString.Index> {
        (..<_rootEnd).relative(to: _path._storage)
    }
}

@available(System 0.0.1, *)
extension FilePath: _PlatformStringable {
    func _withPlatformString<Result>(_ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result) rethrows -> Result {
        unsafe try _storage.withPlatformString(body)
    }

    init(_platformString: UnsafePointer<CInterop.PlatformChar>) {
        unsafe self.init(SystemString(platformString: _platformString))
    }

}

internal func _makeExtension(_ ext: String) -> SystemString {
    var result = SystemString()
    result.append(.dot)
    result.append(contentsOf: ext.utf8.lazy.map { SystemChar(ascii: Unicode.Scalar($0)) })
    return result
}

@available(System 0.0.2, *)
extension FilePath.Root {
    internal init?(_ str: SystemString) {
        let path = FilePath(str)
        guard let root = path.root, path.components.isEmpty else {
            return nil
        }
        self = root
        self._invariantCheck()
    }
}

@available(System 0.0.2, *)
extension FilePath.Root {
    internal func _invariantCheck() {
        #if DEBUG
            precondition(self._rootEnd > _path._storage.startIndex)

        #endif
    }
}
