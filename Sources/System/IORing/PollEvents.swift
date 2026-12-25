// This source file is part of the Swift System open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

#if compiler(>=6.2) && $Lifetimes
    #if os(Linux)
        extension IORing.Request {
            public struct PollEvents: OptionSet, Hashable, Codable {
                public let rawValue: UInt32

                @inlinable
                public init(rawValue: UInt32) {
                    self.rawValue = rawValue
                }

                @usableFromInline
                init(_ event: Event) {
                    self.rawValue = event.rawValue
                }

                @usableFromInline
                enum Event: UInt32, RawRepresentable, Hashable, CaseIterable {
                    case readable = 0x0001
                    case priorityData = 0x0002
                    case writable = 0x0004
                    case error = 0x0008
                    case hangUp = 0x0010
                    case invalidDescriptor = 0x0020
                    case peerClosed = 0x2000
                }

                @inlinable
                public static var readable: PollEvents { PollEvents(.readable) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "readable")
                public static var POLLIN: PollEvents { readable }

                @inlinable
                public static var priorityData: PollEvents { PollEvents(.priorityData) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "priorityData")
                public static var POLLPRI: PollEvents { priorityData }

                @inlinable
                public static var writable: PollEvents { PollEvents(.writable) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "writable")
                public static var POLLOUT: PollEvents { writable }

                @inlinable
                public static var error: PollEvents { PollEvents(.error) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "error")
                public static var POLLERR: PollEvents { error }

                @inlinable
                public static var hangUp: PollEvents { PollEvents(.hangUp) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "hangUp")
                public static var POLLHUP: PollEvents { hangUp }

                @inlinable
                public static var invalidDescriptor: PollEvents {
                    PollEvents(.invalidDescriptor)
                }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "invalidDescriptor")
                public static var POLLNVAL: PollEvents { invalidDescriptor }

                @inlinable
                public static var peerClosed: PollEvents { PollEvents(.peerClosed) }

                @_alwaysEmitIntoClient
                @available(*, unavailable, renamed: "peerClosed")
                public static var POLLRDHUP: PollEvents { peerClosed }
            }
        }
    #endif
#endif

#if compiler(>=6.2) && $Lifetimes && os(Linux)
    extension UInt32 {
        @inlinable internal init(_ brand: IORing.Request.PollEvents) { self = brand.rawValue }
    }
#endif
