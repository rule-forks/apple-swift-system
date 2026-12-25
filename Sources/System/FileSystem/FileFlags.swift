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
// |------------------------------------------------------------------|
// | FileFlags        | Darwin        | FreeBSD       | OpenBSD       |
// |------------------|---------------|---------------|---------------|
// | noDump           | UF_NODUMP     | UF_NODUMP     | UF_NODUMP     |
// | userImmutable    | UF_IMMUTABLE  | UF_IMMUTABLE  | UF_IMMUTABLE  |
// | userAppend       | UF_APPEND     | UF_APPEND     | UF_APPEND     |
// | archived         | SF_ARCHIVED   | SF_ARCHIVED   | SF_ARCHIVED   |
// | systemImmutable  | SF_IMMUTABLE  | SF_IMMUTABLE  | SF_IMMUTABLE  |
// | systemAppend     | SF_APPEND     | SF_APPEND     | SF_APPEND     |
// | opaque           | UF_OPAQUE     | UF_OPAQUE     | N/A           |
// | hidden           | UF_HIDDEN     | UF_HIDDEN     | N/A           |
// | systemNoUnlink   | SF_NOUNLINK   | SF_NOUNLINK   | N/A           |
// | compressed       | UF_COMPRESSED | N/A           | N/A           |
// | tracked          | UF_TRACKED    | N/A           | N/A           |
// | dataVault        | UF_DATAVAULT  | N/A           | N/A           |
// | restricted       | SF_RESTRICTED | N/A           | N/A           |
// | firmlink         | SF_FIRMLINK   | N/A           | N/A           |
// | dataless         | SF_DATALESS   | N/A           | N/A           |
// | userNoUnlink     | N/A           | UF_NOUNLINK   | N/A           |
// | offline          | N/A           | UF_OFFLINE    | N/A           |
// | readOnly         | N/A           | UF_READONLY   | N/A           |
// | reparse          | N/A           | UF_REPARSE    | N/A           |
// | sparse           | N/A           | UF_SPARSE     | N/A           |
// | system           | N/A           | UF_SYSTEM     | N/A           |
// | snapshot         | N/A           | SF_SNAPSHOT   | N/A           |
// |------------------|---------------|---------------|---------------|

#if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)

    @frozen
    @available(System 1.7.0, *)
    public struct FileFlags: OptionSet, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public let rawValue: CInterop.FileFlags

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.FileFlags) { self.rawValue = rawValue }

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var opaque: FileFlags { FileFlags(rawValue: _UF_OPAQUE) }

            @_alwaysEmitIntoClient
            public static var hidden: FileFlags { FileFlags(rawValue: _UF_HIDDEN) }

            @_alwaysEmitIntoClient
            public static var systemNoUnlink: FileFlags { FileFlags(rawValue: _SF_NOUNLINK) }
        #endif

        #if SYSTEM_PACKAGE_DARWIN
            @_alwaysEmitIntoClient
            public static var compressed: FileFlags { FileFlags(rawValue: _UF_COMPRESSED) }

            @_alwaysEmitIntoClient
            public static var tracked: FileFlags { FileFlags(rawValue: _UF_TRACKED) }

            @_alwaysEmitIntoClient
            public static var dataVault: FileFlags { FileFlags(rawValue: _UF_DATAVAULT) }

            @_alwaysEmitIntoClient
            public static var restricted: FileFlags { FileFlags(rawValue: _SF_RESTRICTED) }

            @_alwaysEmitIntoClient
            public static var firmlink: FileFlags { FileFlags(rawValue: _SF_FIRMLINK) }

            @_alwaysEmitIntoClient
            public static var dataless: FileFlags { FileFlags(rawValue: _SF_DATALESS) }
        #endif

        #if os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var userNoUnlink: FileFlags { FileFlags(rawValue: _UF_NOUNLINK) }

            @_alwaysEmitIntoClient
            public static var offline: FileFlags { FileFlags(rawValue: _UF_OFFLINE) }

            @_alwaysEmitIntoClient
            public static var readOnly: FileFlags { FileFlags(rawValue: _UF_READONLY) }

            @_alwaysEmitIntoClient
            public static var reparse: FileFlags { FileFlags(rawValue: _UF_REPARSE) }

            @_alwaysEmitIntoClient
            public static var sparse: FileFlags { FileFlags(rawValue: _UF_SPARSE) }

            @_alwaysEmitIntoClient
            public static var system: FileFlags { FileFlags(rawValue: _UF_SYSTEM) }

            @_alwaysEmitIntoClient
            public static var snapshot: FileFlags { FileFlags(rawValue: _SF_SNAPSHOT) }
        #endif
    }

    @available(System 1.7.0, *)
    extension FileFlags {

        @_alwaysEmitIntoClient
        public static var noDump: FileFlags { FileFlags(rawValue: _UF_NODUMP) }

        @_alwaysEmitIntoClient
        public static var userImmutable: FileFlags { FileFlags(rawValue: _UF_IMMUTABLE) }

        @_alwaysEmitIntoClient
        public static var userAppend: FileFlags { FileFlags(rawValue: _UF_APPEND) }

        @_alwaysEmitIntoClient
        public static var archived: FileFlags { FileFlags(rawValue: _SF_ARCHIVED) }

        @_alwaysEmitIntoClient
        public static var systemImmutable: FileFlags { FileFlags(rawValue: _SF_IMMUTABLE) }

        @_alwaysEmitIntoClient
        public static var systemAppend: FileFlags { FileFlags(rawValue: _SF_APPEND) }
    }
#endif

#if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
    @available(System 1.7.0, *)
    extension CInterop.FileFlags {
        @inlinable internal init(_ brand: FileFlags) { self = brand.rawValue }
    }
#endif
