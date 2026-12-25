#if os(Linux)
    import SystemPackage
    import Testing

    #if canImport(Glibc)
        import Glibc
    #elseif canImport(Musl)
        import Musl
    #endif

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

        /// Writes and reads at places drawn from a stated seed, through the ring and beside it.
        @Test(.enabled(if: isSupported, "io_uring is off on this machine"))
        func `the ring moves the same bytes as the descriptor's own calls`() throws {
            var seed: UInt64 = 8360
            func next(below bound: Int) -> Int {
                seed &+= 0x9E37_79B9_7F4A_7C15
                var z = seed
                z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
                z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
                return Int((z ^ (z >> 31)) % UInt64(bound))
            }

            // The process's own file: another run of these tests writes elsewhere.
            let path = FilePath("/tmp/apple-swift-system-ring-\(getpid())")
            let file = try FileDescriptor.open(path, .readWrite, options: [.create, .truncate], permissions: .ownerReadWrite)
            defer {
                try? file.close()
                _ = path.withPlatformString { remove($0) }
            }
            var ring = try IORing(queueDepth: 8)
            let out = UnsafeMutableRawBufferPointer.allocate(byteCount: 4096, alignment: 4096)
            let back = UnsafeMutableRawBufferPointer.allocate(byteCount: 4096, alignment: 4096)
            defer {
                out.deallocate()
                back.deallocate()
            }
            let registered = try ring.registerBuffers(out)

            var model: [UInt8] = []
            // More rounds than the queue has entries, so that both rings wrap many times.
            for round in 0..<500 {
                let fixed = !round.isMultiple(of: 2)
                let offset = next(below: 8192)
                // A registered buffer is written whole.
                let count = fixed ? 4096 : 1 + next(below: 4096)
                for index in 0..<count { out[index] = UInt8(next(below: 256)) }
                if model.count < offset + count {
                    model += [UInt8](repeating: 0, count: offset + count - model.count)
                }
                model.replaceSubrange(offset..<offset + count, with: out[0..<count])

                let write: IORing.Request =
                    fixed
                    ? .write(registered[0], into: file, at: UInt64(offset), context: 1)
                    : .write(UnsafeRawBufferPointer(rebasing: out[0..<count]), into: file, at: UInt64(offset), context: 1)
                let prepared = ring.prepare(request: write)
                try ring.submitPreparedRequests()
                let written = try ring.blockingConsumeCompletion()
                #expect(prepared && written.context == 1 && written.result == Int32(count))

                let submitted = try ring.submit(
                    linkedRequests: .read(file, into: UnsafeMutableRawBufferPointer(rebasing: back[0..<count]), at: UInt64(offset), context: 2)
                )
                let read = try ring.blockingConsumeCompletion(timeout: .seconds(5))
                #expect(submitted && read.context == 2 && read.result == Int32(count))
                #expect(back[0..<count].elementsEqual(model[offset..<offset + count]))
            }

            var whole = [UInt8](repeating: 0, count: model.count)
            let length = try whole.withUnsafeMutableBytes { try file.read(fromAbsoluteOffset: 0, into: $0) }
            #expect(length == model.count && whole == model)
        }

        /// The time limit is the kernel's own, so the clock is what is tested.
        @Test(.enabled(if: isSupported, "io_uring is off on this machine"))
        func `a full queue refuses a request and a passed time limit is a timeout`() throws {
            var ring = try IORing(queueDepth: 4)
            for context in 0..<4 {
                let prepared = ring.prepare(request: .nop(context: UInt64(context)))
                #expect(prepared)
            }
            let refused = !ring.prepare(request: .nop())
            #expect(refused)
            try ring.submitPreparedRequests()
            var contexts: [UInt64] = []
            while let completion = ring.tryConsumeCompletion() { contexts.append(completion.context) }
            #expect(contexts == [0, 1, 2, 3])

            for limit in [Duration.zero, .milliseconds(1), .milliseconds(-1), .seconds(-1)] {
                #expect(throws: Errno.timeout) {
                    _ = try ring.blockingConsumeCompletion(timeout: limit)
                }
            }
        }
    }
#endif
