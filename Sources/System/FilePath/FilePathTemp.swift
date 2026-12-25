// This source file is part of the Swift System open source project
//
// Copyright (c) 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// This file was changed from apple/swift-system 1.9.1.

// MARK: - API

internal func withTemporaryFilePath<R>(
    basename: FilePath.Component,
    _ body: (FilePath) throws -> R
) throws -> R {
    let temporaryDir = try createUniqueTemporaryDirectory(basename: basename)
    defer {
        try? _recursiveRemove(at: temporaryDir)
    }

    return try body(temporaryDir)
}

private let base64 = Array<UInt8>(
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".utf8
)

private func makeLockedDownDirectory(at path: FilePath) throws -> Bool {
    return unsafe try path.withPlatformString {
        if unsafe system_mkdir($0, 0o700) == 0 {
            return true
        }
        let err = system_errno
        guard err == Errno.fileExists.rawValue else { throw Errno(rawValue: err) }
        return false
    }
}

private func createRandomString(length: Int) -> String {
    return String(
        decoding: (0..<length).map {
            _ in base64[Int.random(in: 0..<64)]
        },
        as: UTF8.self
    )
}

private func createUniqueTemporaryDirectory(
    basename: FilePath.Component
) throws -> FilePath {
    var tempDir = try _getTemporaryDirectory()
    tempDir.append(basename)

    while true {
        tempDir.extension = createRandomString(length: 16)

        if try makeLockedDownDirectory(at: tempDir) {
            return tempDir
        }
    }
}
