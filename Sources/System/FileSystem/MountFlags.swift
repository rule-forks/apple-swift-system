// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift System open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

#if !os(Windows) && !os(WASI)

    @frozen
    @available(System 1.9.0, *)
    public struct MountFlags: OptionSet, Sendable, Hashable, Codable {

        @_alwaysEmitIntoClient
        public let rawValue: CInterop.MountFlags

        @_alwaysEmitIntoClient
        public init(rawValue: CInterop.MountFlags) { self.rawValue = rawValue }

        #if !os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var noDevices: MountFlags { MountFlags(rawValue: _MOUNT_NODEV) }
        #endif

        #if os(Linux) || os(Android)
            @_alwaysEmitIntoClient
            public static var mandatoryLocking: MountFlags { MountFlags(rawValue: _ST_MANDLOCK) }

            @_alwaysEmitIntoClient
            public static var noDirectoryAccessTime: MountFlags { MountFlags(rawValue: _ST_NODIRATIME) }

            @_alwaysEmitIntoClient
            public static var relativeAccessTime: MountFlags { MountFlags(rawValue: _ST_RELATIME) }
        #endif

        #if os(Linux) || os(Android) || os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var noSymlinkFollowing: MountFlags { MountFlags(rawValue: _MOUNT_NOSYMFOLLOW) }
        #endif

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
            @_alwaysEmitIntoClient
            public static var asynchronous: MountFlags { MountFlags(rawValue: _MNT_ASYNC) }

            @_alwaysEmitIntoClient
            public static var exported: MountFlags { MountFlags(rawValue: _MNT_EXPORTED) }

            @_alwaysEmitIntoClient
            public static var local: MountFlags { MountFlags(rawValue: _MNT_LOCAL) }

            @_alwaysEmitIntoClient
            public static var quotasEnabled: MountFlags { MountFlags(rawValue: _MNT_QUOTA) }

            @_alwaysEmitIntoClient
            public static var rootFileSystem: MountFlags { MountFlags(rawValue: _MNT_ROOTFS) }
        #endif

        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var union: MountFlags { MountFlags(rawValue: _MNT_UNION) }

            @_alwaysEmitIntoClient
            public static var automounted: MountFlags { MountFlags(rawValue: _MNT_AUTOMOUNTED) }

            @_alwaysEmitIntoClient
            public static var multiLabel: MountFlags { MountFlags(rawValue: _MNT_MULTILABEL) }
        #endif

        #if os(FreeBSD) || os(OpenBSD)
            @_alwaysEmitIntoClient
            public static var exportedReadOnly: MountFlags { MountFlags(rawValue: _MNT_EXRDONLY) }

            @_alwaysEmitIntoClient
            public static var exportedByDefault: MountFlags { MountFlags(rawValue: _MNT_DEFEXPORTED) }

            @_alwaysEmitIntoClient
            public static var exportedAnonymously: MountFlags { MountFlags(rawValue: _MNT_EXPORTANON) }

            @_alwaysEmitIntoClient
            public static var softUpdates: MountFlags { MountFlags(rawValue: _MNT_SOFTDEP) }
        #endif

        #if SYSTEM_PACKAGE_DARWIN
            @_alwaysEmitIntoClient
            public static var contentProtection: MountFlags { MountFlags(rawValue: _MNT_CPROTECT) }

            @_alwaysEmitIntoClient
            public static var removable: MountFlags { MountFlags(rawValue: _MNT_REMOVABLE) }

            @_alwaysEmitIntoClient
            public static var quarantined: MountFlags { MountFlags(rawValue: _MNT_QUARANTINE) }

            @_alwaysEmitIntoClient
            public static var supportsVolfs: MountFlags { MountFlags(rawValue: _MNT_DOVOLFS) }

            @_alwaysEmitIntoClient
            public static var noBrowsing: MountFlags { MountFlags(rawValue: _MNT_DONTBROWSE) }

            @_alwaysEmitIntoClient
            public static var ignoresOwnership: MountFlags { MountFlags(rawValue: _MNT_IGNORE_OWNERSHIP) }

            @_alwaysEmitIntoClient
            public static var journaled: MountFlags { MountFlags(rawValue: _MNT_JOURNALED) }

            @_alwaysEmitIntoClient
            public static var noUserExtendedAttributes: MountFlags { MountFlags(rawValue: _MNT_NOUSERXATTR) }

            @_alwaysEmitIntoClient
            public static var defersWrites: MountFlags { MountFlags(rawValue: _MNT_DEFWRITE) }

            @_alwaysEmitIntoClient
            public static var noSymlinkFollowingAtMountPoint: MountFlags { MountFlags(rawValue: _MNT_NOFOLLOW) }

            @_alwaysEmitIntoClient
            public static var snapshot: MountFlags { MountFlags(rawValue: _MNT_SNAPSHOT) }

            @_alwaysEmitIntoClient
            public static var strictAccessTime: MountFlags { MountFlags(rawValue: _MNT_STRICTATIME) }
        #endif

        #if os(FreeBSD)
            @_alwaysEmitIntoClient
            public static var exportedWithKerberos: MountFlags { MountFlags(rawValue: _MNT_EXKERB) }

            @_alwaysEmitIntoClient
            public static var exportedPublicly: MountFlags { MountFlags(rawValue: _MNT_EXPUBLIC) }

            @_alwaysEmitIntoClient
            public static var posixACLs: MountFlags { MountFlags(rawValue: _MNT_ACLS) }

            @_alwaysEmitIntoClient
            public static var geomJournaled: MountFlags { MountFlags(rawValue: _MNT_GJOURNAL) }

            @_alwaysEmitIntoClient
            public static var excludedFromDiskFreeReports: MountFlags { MountFlags(rawValue: _MNT_IGNORE) }

            @_alwaysEmitIntoClient
            public static var nfs4ACLs: MountFlags { MountFlags(rawValue: _MNT_NFS4ACLS) }

            @_alwaysEmitIntoClient
            public static var noClusteredReads: MountFlags { MountFlags(rawValue: _MNT_NOCLUSTERR) }

            @_alwaysEmitIntoClient
            public static var noClusteredWrites: MountFlags { MountFlags(rawValue: _MNT_NOCLUSTERW) }

            @_alwaysEmitIntoClient
            public static var setUserIDDirectories: MountFlags { MountFlags(rawValue: _MNT_SUIDDIR) }

            @_alwaysEmitIntoClient
            public static var softUpdatesJournaling: MountFlags { MountFlags(rawValue: _MNT_SUJ) }

            @_alwaysEmitIntoClient
            public static var untrusted: MountFlags { MountFlags(rawValue: _MNT_UNTRUSTED) }

            @_alwaysEmitIntoClient
            public static var userMounted: MountFlags { MountFlags(rawValue: _MNT_USER) }

            @_alwaysEmitIntoClient
            public static var verified: MountFlags { MountFlags(rawValue: _MNT_VERIFIED) }
        #endif

        #if os(OpenBSD)
            @_alwaysEmitIntoClient
            public static var noPermissionChecks: MountFlags { MountFlags(rawValue: _MNT_NOPERM) }

            @_alwaysEmitIntoClient
            public static var writeExecuteAllowed: MountFlags { MountFlags(rawValue: _MNT_WXALLOWED) }
        #endif
    }

    @available(System 1.9.0, *)
    extension MountFlags: CustomStringConvertible, CustomDebugStringConvertible {
        @inline(never)
        public var description: String {
            #if SYSTEM_PACKAGE_DARWIN
                let descriptions: [(Element, StaticString)] = [
                    (.readOnly, ".readOnly"),
                    (.synchronous, ".synchronous"),
                    (.noExecution, ".noExecution"),
                    (.noSetUserID, ".noSetUserID"),
                    (.noAccessTime, ".noAccessTime"),
                    (.noDevices, ".noDevices"),
                    (.asynchronous, ".asynchronous"),
                    (.exported, ".exported"),
                    (.local, ".local"),
                    (.quotasEnabled, ".quotasEnabled"),
                    (.rootFileSystem, ".rootFileSystem"),
                    (.union, ".union"),
                    (.automounted, ".automounted"),
                    (.multiLabel, ".multiLabel"),
                    (.contentProtection, ".contentProtection"),
                    (.removable, ".removable"),
                    (.quarantined, ".quarantined"),
                    (.supportsVolfs, ".supportsVolfs"),
                    (.noBrowsing, ".noBrowsing"),
                    (.ignoresOwnership, ".ignoresOwnership"),
                    (.journaled, ".journaled"),
                    (.noUserExtendedAttributes, ".noUserExtendedAttributes"),
                    (.defersWrites, ".defersWrites"),
                    (.noSymlinkFollowingAtMountPoint, ".noSymlinkFollowingAtMountPoint"),
                    (.snapshot, ".snapshot"),
                    (.strictAccessTime, ".strictAccessTime"),
                ]
            #elseif os(FreeBSD)
                let descriptions: [(Element, StaticString)] = [
                    (.readOnly, ".readOnly"),
                    (.synchronous, ".synchronous"),
                    (.noExecution, ".noExecution"),
                    (.noSetUserID, ".noSetUserID"),
                    (.noAccessTime, ".noAccessTime"),
                    (.noSymlinkFollowing, ".noSymlinkFollowing"),
                    (.asynchronous, ".asynchronous"),
                    (.exported, ".exported"),
                    (.local, ".local"),
                    (.quotasEnabled, ".quotasEnabled"),
                    (.rootFileSystem, ".rootFileSystem"),
                    (.union, ".union"),
                    (.automounted, ".automounted"),
                    (.multiLabel, ".multiLabel"),
                    (.exportedReadOnly, ".exportedReadOnly"),
                    (.exportedByDefault, ".exportedByDefault"),
                    (.exportedAnonymously, ".exportedAnonymously"),
                    (.softUpdates, ".softUpdates"),
                    (.exportedWithKerberos, ".exportedWithKerberos"),
                    (.exportedPublicly, ".exportedPublicly"),
                    (.posixACLs, ".posixACLs"),
                    (.geomJournaled, ".geomJournaled"),
                    (.excludedFromDiskFreeReports, ".excludedFromDiskFreeReports"),
                    (.nfs4ACLs, ".nfs4ACLs"),
                    (.noClusteredReads, ".noClusteredReads"),
                    (.noClusteredWrites, ".noClusteredWrites"),
                    (.setUserIDDirectories, ".setUserIDDirectories"),
                    (.softUpdatesJournaling, ".softUpdatesJournaling"),
                    (.untrusted, ".untrusted"),
                    (.userMounted, ".userMounted"),
                    (.verified, ".verified"),
                ]
            #elseif os(OpenBSD)
                let descriptions: [(Element, StaticString)] = [
                    (.readOnly, ".readOnly"),
                    (.synchronous, ".synchronous"),
                    (.noExecution, ".noExecution"),
                    (.noSetUserID, ".noSetUserID"),
                    (.noAccessTime, ".noAccessTime"),
                    (.noDevices, ".noDevices"),
                    (.asynchronous, ".asynchronous"),
                    (.exported, ".exported"),
                    (.local, ".local"),
                    (.quotasEnabled, ".quotasEnabled"),
                    (.rootFileSystem, ".rootFileSystem"),
                    (.exportedReadOnly, ".exportedReadOnly"),
                    (.exportedByDefault, ".exportedByDefault"),
                    (.exportedAnonymously, ".exportedAnonymously"),
                    (.softUpdates, ".softUpdates"),
                    (.noPermissionChecks, ".noPermissionChecks"),
                    (.writeExecuteAllowed, ".writeExecuteAllowed"),
                ]
            #elseif os(Linux) || os(Android)
                let descriptions: [(Element, StaticString)] = [
                    (.readOnly, ".readOnly"),
                    (.synchronous, ".synchronous"),
                    (.noExecution, ".noExecution"),
                    (.noSetUserID, ".noSetUserID"),
                    (.noAccessTime, ".noAccessTime"),
                    (.noDevices, ".noDevices"),
                    (.mandatoryLocking, ".mandatoryLocking"),
                    (.noDirectoryAccessTime, ".noDirectoryAccessTime"),
                    (.relativeAccessTime, ".relativeAccessTime"),
                    (.noSymlinkFollowing, ".noSymlinkFollowing"),
                ]
            #endif

            return _buildDescription(descriptions)
        }

        public var debugDescription: String { self.description }
    }

    @available(System 1.9.0, *)
    extension MountFlags {

        @_alwaysEmitIntoClient
        public static var readOnly: MountFlags { MountFlags(rawValue: _MOUNT_RDONLY) }

        @_alwaysEmitIntoClient
        public static var synchronous: MountFlags { MountFlags(rawValue: _MOUNT_SYNCHRONOUS) }

        @_alwaysEmitIntoClient
        public static var noExecution: MountFlags { MountFlags(rawValue: _MOUNT_NOEXEC) }

        @_alwaysEmitIntoClient
        public static var noSetUserID: MountFlags { MountFlags(rawValue: _MOUNT_NOSUID) }

        @_alwaysEmitIntoClient
        public static var noAccessTime: MountFlags { MountFlags(rawValue: _MOUNT_NOATIME) }
    }

#endif

#if !os(Windows) && !os(WASI)
    @available(System 1.9.0, *)
    extension CInterop.MountFlags {
        @inlinable internal init(_ brand: MountFlags) { self = brand.rawValue }
    }
#endif
