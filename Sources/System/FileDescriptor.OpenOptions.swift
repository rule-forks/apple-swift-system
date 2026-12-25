// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

@available(System 0.0.1, *)
extension FileDescriptor {

    @frozen
    @available(System 0.0.1, *)
    public struct OpenOptions: OptionSet, Sendable, Hashable, Codable {
        @_alwaysEmitIntoClient
        public var rawValue: CInt

        @_alwaysEmitIntoClient
        public init(rawValue: CInt) { self.rawValue = rawValue }

        #if !os(Windows)
            @_alwaysEmitIntoClient
            public static var nonBlocking: OpenOptions { .init(rawValue: _O_NONBLOCK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "nonBlocking")
            public static var O_NONBLOCK: OpenOptions { nonBlocking }
        #endif

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var sharedLock: OpenOptions { .init(rawValue: _O_SHLOCK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "sharedLock")
            public static var O_SHLOCK: OpenOptions { sharedLock }

            @_alwaysEmitIntoClient
            public static var exclusiveLock: OpenOptions { .init(rawValue: _O_EXLOCK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "exclusiveLock")
            public static var O_EXLOCK: OpenOptions { exclusiveLock }
        #endif

        #if !os(Windows)
            @_alwaysEmitIntoClient
            public static var noFollow: OpenOptions { .init(rawValue: _O_NOFOLLOW) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "noFollow")
            public static var O_NOFOLLOW: OpenOptions { noFollow }

            @_alwaysEmitIntoClient
            public static var directory: OpenOptions { .init(rawValue: _O_DIRECTORY) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "directory")
            public static var O_DIRECTORY: OpenOptions { directory }
        #endif

        #if os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var sync: OpenOptions { .init(rawValue: _O_SYNC) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "sync")
            public static var O_SYNC: OpenOptions { sync }
        #endif

        #if SYSTEM_PACKAGE_DARWIN
            @_alwaysEmitIntoClient
            public static var symlink: OpenOptions { .init(rawValue: _O_SYMLINK) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "symlink")
            public static var O_SYMLINK: OpenOptions { symlink }

            @_alwaysEmitIntoClient
            public static var eventOnly: OpenOptions { .init(rawValue: _O_EVTONLY) }

            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "eventOnly")
            public static var O_EVTONLY: OpenOptions { eventOnly }
        #endif

        #if os(Windows)
            @_alwaysEmitIntoClient
            @available(*, unavailable, renamed: "closeOnExec")
            public static var O_NOINHERIT: OpenOptions { closeOnExec }
        #endif
    }
}

@available(System 0.0.1, *)
extension FileDescriptor.OpenOptions: CustomStringConvertible, CustomDebugStringConvertible {
    @inline(never)
    public var description: String {
        #if SYSTEM_PACKAGE_DARWIN
            let descriptions: [(Element, StaticString)] = [
                (.nonBlocking, ".nonBlocking"),
                (.append, ".append"),
                (.create, ".create"),
                (.truncate, ".truncate"),
                (.exclusiveCreate, ".exclusiveCreate"),
                (.sharedLock, ".sharedLock"),
                (.exclusiveLock, ".exclusiveLock"),
                (.noFollow, ".noFollow"),
                (.symlink, ".symlink"),
                (.eventOnly, ".eventOnly"),
                (.closeOnExec, ".closeOnExec"),
            ]
        #elseif os(Windows)
            let descriptions: [(Element, StaticString)] = [
                (.append, ".append"),
                (.create, ".create"),
                (.truncate, ".truncate"),
                (.exclusiveCreate, ".exclusiveCreate"),
            ]
        #elseif os(FreeBSD)
            let descriptions: [(Element, StaticString)] = [
                (.nonBlocking, ".nonBlocking"),
                (.append, ".append"),
                (.create, ".create"),
                (.truncate, ".truncate"),
                (.exclusiveCreate, ".exclusiveCreate"),
                (.sharedLock, ".sharedLock"),
                (.exclusiveLock, ".exclusiveLock"),
                (.sync, ".sync"),
                (.noFollow, ".noFollow"),
                (.closeOnExec, ".closeOnExec"),
            ]
        #else
            let descriptions: [(Element, StaticString)] = [
                (.nonBlocking, ".nonBlocking"),
                (.append, ".append"),
                (.create, ".create"),
                (.truncate, ".truncate"),
                (.exclusiveCreate, ".exclusiveCreate"),
                (.noFollow, ".noFollow"),
                (.closeOnExec, ".closeOnExec"),
            ]
        #endif

        return _buildDescription(descriptions)
    }

    public var debugDescription: String { self.description }
}

@available(System 0.0.1, *)
extension FileDescriptor.OpenOptions {

    @_alwaysEmitIntoClient
    public static var append: FileDescriptor.OpenOptions { .init(rawValue: _O_APPEND) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "append")
    public static var O_APPEND: FileDescriptor.OpenOptions { append }

    @_alwaysEmitIntoClient
    public static var create: FileDescriptor.OpenOptions { .init(rawValue: _O_CREAT) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "create")
    public static var O_CREAT: FileDescriptor.OpenOptions { create }

    @_alwaysEmitIntoClient
    public static var truncate: FileDescriptor.OpenOptions { .init(rawValue: _O_TRUNC) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "truncate")
    public static var O_TRUNC: FileDescriptor.OpenOptions { truncate }

    @_alwaysEmitIntoClient
    public static var exclusiveCreate: FileDescriptor.OpenOptions { .init(rawValue: _O_EXCL) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "exclusiveCreate")
    public static var O_EXCL: FileDescriptor.OpenOptions { exclusiveCreate }

    @_alwaysEmitIntoClient
    public static var closeOnExec: FileDescriptor.OpenOptions { .init(rawValue: _O_CLOEXEC) }

    @_alwaysEmitIntoClient
    @available(*, unavailable, renamed: "closeOnExec")
    public static var O_CLOEXEC: FileDescriptor.OpenOptions { closeOnExec }
}

@available(System 0.0.1, *)
extension CInt {
    @inlinable internal init(_ brand: FileDescriptor.OpenOptions) { self = brand.rawValue }
}
