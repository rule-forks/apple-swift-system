// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// Syscall mocking support.
//
// NOTE: This is currently the bare minimum needed for System's testing purposes, though we do
// eventually want to expose some solution to users.
//
// Mocking is contextual, accessible through MockingDriver.withMockingEnabled. Mocking
// state, including whether it is enabled, is stored in thread-local storage. Mocking is only
// enabled in testing builds of System currently, to minimize runtime overhead of release builds.
//

#if ENABLE_MOCKING
    internal struct Trace {
        internal struct Entry {

            internal var name: String
            internal var arguments: [AnyHashable]

            internal init(name: String, _ arguments: [AnyHashable]) {
                self.name = name
                self.arguments = arguments
            }
        }

        private var entries: [Entry] = []
        private var firstEntry: Int = 0

        internal var isEmpty: Bool { firstEntry >= entries.count }

        internal mutating func dequeue() -> Entry? {
            guard !self.isEmpty else { return nil }
            defer { firstEntry += 1 }
            return entries[firstEntry]
        }

        fileprivate mutating func add(_ e: Entry) {
            entries.append(e)
        }
    }

    internal enum ForceErrno: Equatable {
        case none
        case always(errno: CInt)

        case counted(errno: CInt, count: Int)
    }

    internal class MockingDriver {
        internal var trace = Trace()

        internal var forceErrno = ForceErrno.none

        fileprivate var forceWindowsSyntaxForPaths: Bool? = nil
    }

    private let driverKey: _PlatformTLSKey = { makeTLSKey() }()

    internal var currentMockingDriver: MockingDriver? {
        #if !ENABLE_MOCKING
            fatalError("Contextual mocking in non-mocking build")
        #endif

        guard let rawPtr = unsafe getTLS(driverKey) else { return nil }

        return unsafe Unmanaged<MockingDriver>.fromOpaque(rawPtr).takeUnretainedValue()
    }

    extension MockingDriver {
        internal static func withMockingEnabled(
            _ f: (MockingDriver) throws -> Void
        ) rethrows {
            let priorMocking = currentMockingDriver
            let driver = MockingDriver()

            defer {
                if let object = priorMocking {
                    unsafe setTLS(driverKey, Unmanaged.passUnretained(object).toOpaque())
                } else {
                    setTLS(driverKey, nil)
                }
                _fixLifetime(driver)
            }

            unsafe setTLS(driverKey, Unmanaged.passUnretained(driver).toOpaque())
            return try f(driver)
        }
    }

    @inline(never)
    private var contextualMockingEnabled: Bool {
        return currentMockingDriver != nil
    }

    extension MockingDriver {
        internal static var enabled: Bool { mockingEnabled }

        internal static var forceWindowsPaths: Bool? {
            currentMockingDriver?.forceWindowsSyntaxForPaths
        }
    }

#endif

@inline(__always)
internal var mockingEnabled: Bool {
    #if ENABLE_MOCKING
        return contextualMockingEnabled
    #else
        return false
    #endif
}

@inline(__always)
internal var forceWindowsPaths: Bool? {
    #if !ENABLE_MOCKING
        return nil
    #else
        return MockingDriver.forceWindowsPaths
    #endif
}

#if ENABLE_MOCKING
    private func originalSyscallName(_ function: String) -> String {
        precondition(function.starts(with: "system_"))
        return String(function.dropFirst("system_".count).prefix { $0 != "(" })
    }

    private func mockImpl(
        name: String,
        path: UnsafePointer<CInterop.PlatformChar>?,
        _ args: [AnyHashable]
    ) -> CInt {
        precondition(mockingEnabled)
        let origName = originalSyscallName(name)
        guard let driver = currentMockingDriver else {
            fatalError("Mocking requested from non-mocking context")
        }
        var mockArgs: Array<AnyHashable> = []
        if let p = unsafe path {
            unsafe mockArgs.append(String(_errorCorrectingPlatformString: p))
        }
        mockArgs.append(contentsOf: args)
        driver.trace.add(Trace.Entry(name: origName, mockArgs))

        switch driver.forceErrno {
        case .none: break

        case .always(let e):
            system_errno = e
            return -1

        case .counted(let e, let count):
            assert(count >= 1)
            system_errno = e
            driver.forceErrno = count > 1 ? .counted(errno: e, count: count - 1) : .none
            return -1
        }

        return 0
    }

    internal func _mock(
        name: String = #function,
        path: UnsafePointer<CInterop.PlatformChar>? = nil,
        _ args: AnyHashable...
    ) -> CInt {
        return unsafe mockImpl(name: name, path: path, args)
    }
    internal func _mockInt(
        name: String = #function,
        path: UnsafePointer<CInterop.PlatformChar>? = nil,
        _ args: AnyHashable...
    ) -> Int {
        unsafe Int(mockImpl(name: name, path: path, args))
    }

    internal func _mockOffT(
        name: String = #function,
        path: UnsafePointer<CInterop.PlatformChar>? = nil,
        _ args: AnyHashable...
    ) -> _COffT {
        unsafe _COffT(mockImpl(name: name, path: path, args))
    }
#endif

internal func _withWindowsPaths(enabled: Bool, _ body: () -> Void) {
    #if ENABLE_MOCKING
        MockingDriver.withMockingEnabled { driver in
            driver.forceWindowsSyntaxForPaths = enabled
            body()
        }
    #else
        body()
    #endif
}
