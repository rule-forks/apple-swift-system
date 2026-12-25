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

#if !os(Windows)
    @frozen
    @available(System 1.7.0, *)
    public struct FileMode: RawRepresentable, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public var rawValue: CInterop.Mode

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.Mode) { self.rawValue = rawValue }

        @_alwaysEmitIntoClient
        public init(type: FileType, permissions: FilePermissions) {
            self.rawValue = (type.rawValue & _MODE_FILETYPE_MASK) | (permissions.rawValue & _MODE_PERMISSIONS_MASK)
        }
    }

    @available(System 1.7.0, *)
    extension FileMode {

        @_alwaysEmitIntoClient
        public var type: FileType {
            get { FileType(rawValue: rawValue & _MODE_FILETYPE_MASK) }
            set { rawValue = (rawValue & ~_MODE_FILETYPE_MASK) | (CInterop.Mode(newValue) & _MODE_FILETYPE_MASK) }
        }

        @_alwaysEmitIntoClient
        public var permissions: FilePermissions {
            get { FilePermissions(rawValue: rawValue & _MODE_PERMISSIONS_MASK) }
            set { rawValue = (rawValue & ~_MODE_PERMISSIONS_MASK) | (CInterop.Mode(newValue) & _MODE_PERMISSIONS_MASK) }
        }
    }
#endif

#if !os(Windows)
    @available(System 1.7.0, *)
    extension CInterop.Mode {
        @inlinable internal init(_ brand: FileMode) { self = brand.rawValue }
    }
#endif
