// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2026 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

#if SYSTEM_PACKAGE_DARWIN
    public import Darwin
#elseif os(Windows)
    public import ucrt
#elseif canImport(Glibc)
    #if os(Linux)
        @_exported public import CSystemStatFS
    #endif
    public import Glibc
#elseif canImport(Musl)
    public import Musl
#elseif canImport(WASILibc)
    public import WASILibc
#elseif canImport(Android)
    public import Android
#else
    #error("Unsupported Platform")
#endif

#if os(Windows)
    public typealias CModeT = CInt
#else
    @available(System 0.0.1, *)
    public typealias CModeT = mode_t
#endif

@available(System 0.0.2, *)
public enum CInterop {
    #if os(Windows)
        public typealias Mode = CInt
    #else
        public typealias Mode = mode_t
    #endif

    #if os(Windows)
        public typealias PlatformChar = UInt16
    #else
        public typealias PlatformChar = CInterop.Char
    #endif

    #if os(Windows)
        public typealias PlatformUnicodeEncoding = UTF16
    #else
        public typealias PlatformUnicodeEncoding = UTF8
    #endif
}

#if !os(Windows)
    @available(System 0.0.2, *)
    extension CInterop {
        public typealias Stat = stat

        @_alwaysEmitIntoClient
        public static func stat(_ path: UnsafePointer<CChar>, _ s: inout CInterop.Stat) -> Int32 {
            unsafe system_stat(path, &s)
        }
    }

    @available(System 1.7.0, *)
    extension CInterop {
        public typealias DeviceID = dev_t
        public typealias Inode = ino_t
        public typealias UserID = uid_t
        public typealias GroupID = gid_t
        #if SYSTEM_PACKAGE_DARWIN || os(FreeBSD) || os(OpenBSD)
            public typealias FileFlags = UInt32
        #endif
    }

    #if !os(WASI)
        @available(System 1.9.0, *)
        extension CInterop {
            public typealias StatFS = statfs

            #if SYSTEM_PACKAGE_DARWIN || os(OpenBSD)
                public typealias MountFlags = UInt32
            #elseif os(FreeBSD)
                public typealias MountFlags = UInt64
            #else
                public typealias MountFlags = CUnsignedLong
            #endif

            public typealias FileSystemID = fsid_t
        }
    #endif
#endif

@available(System 0.0.2, *)
extension CInterop {

    public typealias Char = CChar
}
