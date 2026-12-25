// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift System open source project
//
// Copyright (c) 2025 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

// |------------------------|
// | Swift API to C Mapping |
// |----------------------------------------|
// | FileType         | Unix-like Platforms |
// |------------------|---------------------|
// | directory        | S_IFDIR             |
// | characterSpecial | S_IFCHR             |
// | blockSpecial     | S_IFBLK             |
// | regular          | S_IFREG             |
// | fifo             | S_IFIFO             |
// | symbolicLink     | S_IFLNK             |
// | socket           | S_IFSOCK            |
// |------------------|---------------------|
//
// |------------------------------------------------------------------|
// | FileType         | Darwin  | FreeBSD | Other Unix-like Platforms |
// |------------------|---------|---------|---------------------------|
// | whiteout         | S_IFWHT | S_IFWHT | N/A                       |
// |------------------|---------|---------|---------------------------|

#if !os(Windows)
    @frozen
    @available(System 1.7.0, *)
    public struct FileType: RawRepresentable, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.Mode

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.Mode) { self.rawValue = rawValue }

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var whiteout: FileType { FileType(rawValue: _S_IFWHT) }
        #endif
    }

    @available(System 1.7.0, *)
    extension FileType {

        @_alwaysEmitIntoClient
        public static var directory: FileType { FileType(rawValue: _S_IFDIR) }

        @_alwaysEmitIntoClient
        public static var characterSpecial: FileType { FileType(rawValue: _S_IFCHR) }

        @_alwaysEmitIntoClient
        public static var blockSpecial: FileType { FileType(rawValue: _S_IFBLK) }

        @_alwaysEmitIntoClient
        public static var regular: FileType { FileType(rawValue: _S_IFREG) }

        @_alwaysEmitIntoClient
        public static var fifo: FileType { FileType(rawValue: _S_IFIFO) }

        @_alwaysEmitIntoClient
        public static var symbolicLink: FileType { FileType(rawValue: _S_IFLNK) }

        @_alwaysEmitIntoClient
        public static var socket: FileType { FileType(rawValue: _S_IFSOCK) }
    }
#endif

#if !os(Windows)
    @available(System 1.7.0, *)
    extension CInterop.Mode {
        @inlinable internal init(_ brand: FileType) { self = brand.rawValue }
    }
#endif
