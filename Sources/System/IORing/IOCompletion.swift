// This source file is part of the Swift System open source project
//
// Copyright (c) 2023 - 2025 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

#if compiler(>=6.2) && $Lifetimes
    #if os(Linux)

        public import CSystemIOUring

        extension IORing {
            public struct Completion: ~Copyable {
                @inlinable init(rawValue inRawValue: swift_io_uring_cqe) {
                    rawValue = inRawValue
                }
                @usableFromInline let rawValue: swift_io_uring_cqe
            }
        }

        extension IORing.Completion {
            public struct Flags: OptionSet, Hashable, Codable {
                public let rawValue: UInt32

                @inlinable public init(rawValue: UInt32) {
                    self.rawValue = rawValue
                }
            }
        }

        extension IORing.Completion {
            @inlinable public var context: UInt64 {
                rawValue.user_data
            }

            @inlinable public var userPointer: UnsafeRawPointer? {
                unsafe UnsafeRawPointer(bitPattern: UInt(rawValue.user_data))
            }

            @inlinable public var result: Int32 {
                rawValue.res
            }

            @inlinable public var error: Errno? {
                rawValue.res < 0 ? Errno(rawValue: -rawValue.res) : nil
            }

            @inlinable public var flags: IORing.Completion.Flags {
                IORing.Completion.Flags(rawValue: rawValue.flags & 0x0000_FFFF)
            }

            @inlinable public var bufferIndex: UInt16? {
                guard self.flags.contains(.allocatedBuffer) else { return nil }
                return UInt16(rawValue.flags >> 16)
            }
        }

        extension IORing.Completion.Flags {

            @inlinable public static var allocatedBuffer: IORing.Completion.Flags { IORing.Completion.Flags(rawValue: 1 << 0) }
            @inlinable public static var moreCompletions: IORing.Completion.Flags { IORing.Completion.Flags(rawValue: 1 << 1) }
        }
    #endif
#endif
