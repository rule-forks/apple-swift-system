# swift-system

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `apple/swift-system`. Not affiliated with `apple`.

The API of Apple's [swift-system](https://github.com/apple/swift-system) 1.9.1, over rule.codes' [kernel](https://github.com/rule-codes/kernel).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The module is still `SystemPackage`, and Apple's own tests pass against it, unchanged.

| Apple's name | What gives it here |
|---|---|
| `FileDescriptor`: open, close, read, write, seek, duplicate, resize | the POSIX calls of rule.codes' [iso-9945](https://github.com/rule-codes/iso-9945), which kernel hands on; their typed errors become an `Errno` with the same number |
| `FileDescriptor.pipe`, and duplicating with options | the C library: the pipe of iso-9945 is always closed in a program the process starts, Apple's only when asked |
| `Errno`, `FilePermissions`, `FileMode`, `FileType` | Apple's types over the C library's numbers |
| `Stat`, `StatFS`, `MountFlags`, `FileFlags` | Apple's code: each is the C structure or its bits, which a user reads and writes through `rawValue`. rule.codes' `File.Stats` and `File.System.Stats` keep fewer fields and are read only |
| `FilePath`: finding the root and the components, normal form, prefixes and suffixes | rule.codes' [path](https://github.com/rule-codes/path), read over the bytes `FilePath` holds |
| `FilePath`: what it holds and its coding, normalizing separators, splicing components, extension and stem, text conversions; on POSIX, finding the root | Apple's code: path's answers or costs differ there, or it has no such operation |
| `IORing`: setup, the memory maps, submission, waiting, completions, and registering files, buffers and an event descriptor | `Linux.Kernel.IO.Uring` of rule.codes' [linux-kernel](https://github.com/rule-codes/linux-kernel), which kernel hands on; its typed errors become an `Errno` with the same number |
| `IORing`: the requests and the public types | Apple's code: a request is the 64 bytes of the kernel's entry, which Apple's tests read, and they are copied into rule.codes' ring. The C header `io_uring.h` and the C calls of `CSystem` stay as they were: Apple's tests read the header's types and set up a ring with them, and the calls are part of the API |
| `Mach.Port` | Apple's type over the rights of rule.codes' [apple-darwin](https://github.com/rule-codes/apple-darwin), which allocates, makes, copies, guards and gives them back. The type itself, the names it keeps, `relinquish` and `withBorrowedName` are Apple's code |
| `DeviceID`, `UserID`, `GroupID`, `Inode` and the file-system names of `StatFS` | Apple's code: each is a C number or string under Apple's name |
| `CInterop`, platform strings and their conversions | Apple's code: each names a C type or reads the C bytes as Apple does |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-system", from: "1.9.1")
.product(name: "SystemPackage", package: "swift-system")

// This fork
.package(url: "https://github.com/rule-forks/swift-system", branch: "main")
.product(name: "SystemPackage", package: "swift-system")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the same here as for Apple's, so only the `.package` line changes and each `package:` name stays. Where another dependency still takes Apple's package, as swift-nio does, the root package also sets a mirror, and SwiftPM fetches this fork in its place:

```sh
swift package config set-mirror --original https://github.com/apple/swift-system --mirror https://github.com/rule-forks/swift-system
swift package config set-mirror --original https://github.com/apple/swift-system.git --mirror https://github.com/rule-forks/swift-system
```

SwiftPM reads the two spellings of the address as two. A scratch package on Linux with Swift 6.4.4 that also takes `_NIOFileSystem` of Apple's swift-nio 2.106.1 proved these lines on 25 December 2026: with the mirror it builds. Without the mirror the two addresses are one package identity, and `swift build` had not finished after 19 minutes.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. Apple's code for Windows, WASI, Android and the BSDs is still here, but this fork is not built or tested there.

The fork's own tests, in `Fork Tests`, cover what Apple's tests do not reach: the number of each error, calls with an empty buffer, a descriptor that stays open after a call, and registering files and buffers with a ring again.

No rule.codes package depends on this one.

The swap has a price, measured on 4 Linux cores: a clean release build of a user takes 400 s and resolves 126 packages, against 8 s and 1 package with Apple's. Calls on a descriptor are 2.6 to 4.2 percent slower and iterating a path's components 9.5 percent slower; the other path operations are as fast or faster.

## What is kept from apple/swift-system

Besides what the table names as Apple's code, these files are the original's, byte for byte:

- `Sources/CSystem/include`: the C headers that Apple's tests import, the liburing header among them
- `Sources/CSystem/shims.c`: the C file of the target that holds those headers
- `Sources/CSystemStatFS`: the header of the Linux `statfs` calls behind `StatFS`, which rule.codes does not give with these fields

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, documentation, tests and the code marked above as Apple's are Apple's and the Swift System project authors', under the Apache 2.0 licence with Runtime Library Exception in `LICENSE-APACHE`. The header `io_uring.h` comes from liburing, under the MIT licence in `Sources/CSystem/include/LICENSE-liburing.txt`. Each file that comes from the upstream keeps its header, and a changed one says so.
