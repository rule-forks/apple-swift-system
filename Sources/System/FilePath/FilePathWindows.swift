// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed for rule.codes: roots are parsed by the path package of rule.codes.

struct _Lexer {
    var slice: Slice<SystemString>

    init(_ str: SystemString) {
        self.slice = str[...]
    }
}

extension SystemString {
    internal mutating func _prenormalizeWindowsRoots() -> Index {
        assert(_windowsPaths)
        assert(!self.contains(.slash), "only valid after separator conversion")

        var lexer = _Lexer(self)

        guard lexer.eatBackslash(), lexer.eatBackslash() else {
            return lexer.current
        }

        func expectBackslash() {
            if lexer.eatBackslash() { return }

            let idx = lexer.current
            lexer.clear()
            self.insert(.backslash, at: idx)
            lexer.reset(to: self, at: idx)
            let p = lexer.eatBackslash()
            assert(p)
        }
        func expectComponent() {
            _ = lexer.eatComponent()
            expectBackslash()
        }

        if lexer.eatSigil() != nil {
            expectBackslash()
            if lexer.eatUNC() {
                expectBackslash()
                expectComponent()
                expectComponent()
                return lexer.current
            }
            expectComponent()
            return lexer.current
        }

        expectComponent()
        expectComponent()
        return lexer.current
    }
}

#if os(Windows)
    import WinSDK

    extension UnsafePointer where Pointee == CInterop.PlatformChar {
        internal func withCanonicalPathRepresentation<Result>(_ body: (Self) throws -> Result) throws -> Result {
            let dwLength: DWORD = GetFullPathNameW(self, 0, nil, nil)
            return try withUnsafeTemporaryAllocation(of: WCHAR.self, capacity: Int(dwLength)) { pwszFullPath in
                guard (1..<dwLength).contains(GetFullPathNameW(self, DWORD(pwszFullPath.count), pwszFullPath.baseAddress, nil)) else {
                    throw Errno(rawValue: _mapWindowsErrorToErrno(GetLastError()))
                }

                if let base = pwszFullPath.baseAddress,
                    base[0] == UInt8(ascii: "\\"),
                    base[1] == UInt8(ascii: "\\"),
                    base[2] == UInt8(ascii: "."),
                    base[3] == UInt8(ascii: "\\")
                {
                    return try body(base)
                }

                var pwszCanonicalPath: LPWSTR?
                let flags: ULONG = numericCast(PATHCCH_ALLOW_LONG_PATHS.rawValue)
                let result = PathAllocCanonicalize(pwszFullPath.baseAddress, flags, &pwszCanonicalPath)
                if let pwszCanonicalPath {
                    defer { LocalFree(pwszCanonicalPath) }
                    if result == S_OK {
                        return try body(pwszCanonicalPath)
                    }
                }
                throw Errno(rawValue: _mapWindowsErrorToErrno(WIN32_FROM_HRESULT(result)))
            }
        }
    }

    @inline(__always)
    private func HRESULT_CODE(_ hr: HRESULT) -> DWORD {
        DWORD(hr) & 0xffff
    }

    @inline(__always)
    private func HRESULT_FACILITY(_ hr: HRESULT) -> DWORD {
        DWORD(hr >> 16) & 0x1fff
    }

    @inline(__always)
    private func SUCCEEDED(_ hr: HRESULT) -> Bool {
        hr >= 0
    }

    @inline(__always)
    private func WIN32_FROM_HRESULT(_ hr: HRESULT) -> DWORD {
        if SUCCEEDED(hr) { return ERROR_SUCCESS }
        if HRESULT_FACILITY(hr) == FACILITY_WIN32 {
            return HRESULT_CODE(hr)
        }
        return DWORD(hr)
    }
#endif

extension _Lexer {

    var backslash: SystemChar { .backslash }

    mutating func eatBackslash() -> Bool {
        slice._eat(.backslash) != nil
    }

    mutating func eatSigil() -> SystemChar? {
        let copy = slice
        guard let sigil = slice._eat(.question) ?? slice._eat(.dot) else {
            return nil
        }

        guard isEmpty || slice.first == backslash else {
            slice = copy
            return nil
        }

        return sigil
    }

    mutating func eatUNC() -> Bool {
        slice._eatSequence("UNC".utf8.lazy.map { SystemChar(ascii: Unicode.Scalar($0)) }) != nil
    }

    mutating func eatComponent() -> Range<SystemString.Index> {
        let backslash = self.backslash
        let component =
            slice._eatWhile({ $0 != backslash })
            ?? slice[slice.startIndex..<slice.startIndex]
        return component.indices
    }

    var isEmpty: Bool {
        return slice.isEmpty
    }

    var current: SystemString.Index { slice.startIndex }

    mutating func clear() {
        self = _Lexer(SystemString())
    }

    mutating func reset(to: SystemString, at: SystemString.Index) {
        self.slice = to[at...]
    }
}
