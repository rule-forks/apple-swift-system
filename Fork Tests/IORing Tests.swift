#if os(Linux)
    import SystemPackage
    import Testing

    @Suite
    struct `IORing Tests` {

        static let isSupported: Bool = {
            do {
                _ = try IORing(queueDepth: 1)
                return true
            } catch {
                return false
            }
        }()

        @Test(.enabled(if: isSupported, "io_uring is off on this machine"))
        func `files and buffers register again after they were unregistered`() throws {
            var ring = try IORing(queueDepth: 4)
            let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 16, alignment: 16)
            defer { buffer.deallocate() }

            let files = try ring.registerFileSlots(count: 2).count
            try ring.unregisterFiles()
            let noFiles = ring.registeredFileSlots.isEmpty
            let moreFiles = try ring.registerFileSlots(count: 3).count
            #expect(files == 2 && noFiles && moreFiles == 3)

            let buffers = try ring.registerBuffers(buffer).count
            try ring.unregisterBuffers()
            let noBuffers = ring.registeredBuffers.isEmpty
            let again = try ring.registerBuffers(buffer).count
            #expect(buffers == 1 && noBuffers && again == 1)
        }
    }
#endif
