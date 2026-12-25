// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

internal protocol _StrSlice: _PlatformStringable, Hashable, Codable {
    var _storage: SystemString { get }
    var _range: Range<SystemString.Index> { get }

    init?(_ str: SystemString)

    func _invariantCheck()
}
extension _StrSlice {
    internal var _slice: Slice<SystemString> {
        Slice(base: _storage, bounds: _range)
    }

    internal func _withSystemChars<T>(
        _ f: (UnsafeBufferPointer<SystemChar>) throws -> T
    ) rethrows -> T {
        unsafe try _storage.withNullTerminatedSystemChars {
            unsafe try f(UnsafeBufferPointer(rebasing: $0[_range]))
        }
    }
    internal func _withCodeUnits<T>(
        _ f: (UnsafeBufferPointer<CInterop.PlatformUnicodeEncoding.CodeUnit>) throws -> T
    ) rethrows -> T {
        unsafe try _slice.withCodeUnits(f)
    }

    internal init?(_platformString s: UnsafePointer<CInterop.PlatformChar>) {
        unsafe self.init(SystemString(platformString: s))
    }

    internal func _withPlatformString<Result>(
        _ body: (UnsafePointer<CInterop.PlatformChar>) throws -> Result
    ) rethrows -> Result {
        unsafe try _slice.withPlatformString(body)
    }

    internal var _systemString: SystemString { SystemString(_slice) }
}
extension _StrSlice {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs._slice.elementsEqual(rhs._slice)
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_slice.count)
        for element in _slice {
            hasher.combine(element)
        }
    }
}
