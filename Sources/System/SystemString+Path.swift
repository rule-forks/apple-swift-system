// What `FilePath` asks of rule.codes' path package.
// Licensed under the AGPL 3.0 only, in `LICENSE`.

internal import Ordinal
internal import Path

internal var _pathStyle: Path.Style { _windowsPaths ? .windows : .posix }

extension SystemString {
    @inline(__always)
    internal func _withUnits<Result>(
        _ body: (Span<Path.Char>) -> Result
    ) -> Result {
        nullTerminatedStorage.withUnsafeBufferPointer { buffer in
            unsafe buffer.withMemoryRebound(to: Path.Char.self) { units in
                body(
                    unsafe Span(
                        _unsafeElements: UnsafeBufferPointer(rebasing: units.dropLast())
                    )
                )
            }
        }
    }

    @inline(__always)
    internal func _withLayout<Result>(
        _ body: (borrowing Path.Layout) -> Result
    ) -> Result {
        _withUnits { body(Path.Layout($0, style: _pathStyle)) }
    }

    @inline(__always)
    internal func _rootLength(_ layout: borrowing Path.Layout) -> Int {
        let length = Int(bitPattern: layout.rootEnd)
        let units = layout.units
        guard layout.style == .windows, units.count >= 8, units[0] == 0x5C,
            units[1] == 0x5C
        else { return length }
        let capitals = units[4] == 0x55 && units[5] == 0x4E && units[6] == 0x43
        if units[2] == 0x2E, units[3] == 0x5C, capitals {
            var end = 8
            for _ in 0..<2 {
                while end < units.count, units[end] != 0x5C { end += 1 }
                if end < units.count { end += 1 }
            }
            return end
        }
        if units[2] == 0x3F, units[3] == 0x5C, !capitals, units[7] == 0x5C,
            units[4] | 0x20 == 0x75, units[5] | 0x20 == 0x6E, units[6] | 0x20 == 0x63
        {
            return 8
        }
        return length
    }
}

internal func _isCurrent(_ units: Span<Path.Char>, _ range: Range<Int>) -> Bool {
    range.count == 1 && units[range.lowerBound] == 0x2E
}

internal func _isParent(_ units: Span<Path.Char>, _ range: Range<Int>) -> Bool {
    range.count == 2 && units[range.lowerBound] == 0x2E
        && units[range.lowerBound + 1] == 0x2E
}

internal func _equal(
    _ units: Span<Path.Char>,
    _ range: Range<Ordinal>,
    _ other: Span<Path.Char>,
    _ otherRange: Range<Ordinal>
) -> Bool {
    let lower = Int(bitPattern: range.lowerBound)
    let otherLower = Int(bitPattern: otherRange.lowerBound)
    let count = Int(bitPattern: range.upperBound) - lower
    guard count == Int(bitPattern: otherRange.upperBound) - otherLower else {
        return false
    }
    for offset in 0..<count
    where units[lower + offset] != other[otherLower + offset] {
        return false
    }
    return true
}
