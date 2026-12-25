import SystemPackage
import Testing

@Suite
struct `FileDescriptor Tests` {

    @Test
    func `each failure keeps the number the system gave`() throws {
        let closed = FileDescriptor(rawValue: -1)
        #expect(throws: Errno.badFileDescriptor) { try closed.close() }
        #expect(throws: Errno.badFileDescriptor) { try closed.seek(offset: 0, from: .start) }
        #expect(throws: Errno.badFileDescriptor) { try closed.duplicate() }
        #expect(throws: Errno.badFileDescriptor) { try closed.resize(to: 0) }
        #expect(throws: Errno.badFileDescriptor) { try closed.writeAll([1, 2, 3]) }
        #expect(throws: Errno.noSuchFileOrDirectory) { try FileDescriptor.open("/no/such/file", .readOnly) }
        #expect(throws: Errno.isDirectory) { try FileDescriptor.open("/", .writeOnly) }
        #expect(throws: Errno.notDirectory) { try FileDescriptor.open("/dev/null/file", .readOnly) }

        let pipe = try FileDescriptor.pipe()
        #expect(throws: Errno.illegalSeek) { try pipe.readEnd.seek(offset: 0, from: .start) }
        try pipe.readEnd.close()
        try pipe.writeEnd.close()
    }

    @Test
    func `an empty buffer still asks the system about the descriptor`() throws {
        let closed = FileDescriptor(rawValue: -1)
        let none = UnsafeMutableRawBufferPointer(start: nil, count: 0)
        #expect(throws: Errno.badFileDescriptor) { try closed.read(into: none) }
        #expect(throws: Errno.badFileDescriptor) { try closed.write(UnsafeRawBufferPointer(none)) }

        let null = try FileDescriptor.open("/dev/null", .readWrite)
        #expect(try null.read(into: none) == 0)
        #expect(try null.write(UnsafeRawBufferPointer(none)) == 0)
        try null.close()
    }

    @Test
    func `a descriptor stays open after each call that uses it`() throws {
        let pipe = try FileDescriptor.pipe()
        let copy = try pipe.writeEnd.duplicate()
        #expect(try copy.writeAll([1, 2, 3]) == 3)
        #expect(try copy.writeAll([4]) == 1)
        try copy.close()
        #expect(try pipe.writeEnd.writeAll([5]) == 1)
        var bytes = [UInt8](repeating: 0, count: 8)
        #expect(try bytes.withUnsafeMutableBytes { try pipe.readEnd.read(into: $0) } == 5)
        #expect(bytes.prefix(5) == [1, 2, 3, 4, 5])
        try pipe.readEnd.close()
        try pipe.writeEnd.close()
        #expect(throws: Errno.badFileDescriptor) { try pipe.writeEnd.close() }
    }
}
