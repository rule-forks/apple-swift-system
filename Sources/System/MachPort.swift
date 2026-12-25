// This source file is part of the Swift System open source project
//
// Copyright (c) 2022 - 2025 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// Changed by rule-forks from the original: the rights of a Mach.Port are made, copied, guarded and given back by rule.codes' kernel packages.

#if SYSTEM_PACKAGE_DARWIN

    internal import Kernel
    public import Darwin.Mach

    @available(System 1.4.0, *)
    public protocol MachPortRight {}

    private typealias Right = Apple.Darwin.Kernel.Port

    @available(System 1.4.0, *)
    private func _machRequire<Value: ~Copyable>(
        file: StaticString = #file,
        line: UInt = #line,
        _ body: () throws(Apple.Darwin.Kernel.Port.Error) -> Value
    ) -> Value {
        do throws(Apple.Darwin.Kernel.Port.Error) {
            return try body()
        } catch {
            preconditionFailure(error.description, file: file, line: line)
        }
    }

    @available(System 1.4.0, *)
    @frozen
    public enum Mach {
        @available(System 1.4.0, *)
        public struct Port<RightType: MachPortRight>: ~Copyable {
            @usableFromInline
            internal var _name: mach_port_name_t

            @usableFromInline
            internal var _context: mach_port_context_t

            public init(name: mach_port_name_t) {
                precondition(
                    name != mach_port_name_t(MACH_PORT_NULL),
                    "Mach.Port cannot be initialized with MACH_PORT_NULL"
                )
                self._name = name

                if RightType.self == ReceiveRight.self {
                    precondition(
                        _name != (0xFFFF_FFFF as mach_port_name_t),
                        "Receive rights cannot be dead names"
                    )

                    let secret = mach_port_context_t(UInt32.random(in: .min ... .max))
                    var right = Right.Receive(unchecked: Right.Name(rawValue: name))
                    _machRequire { () throws(Right.Error) in
                        try right.addGuard(context: UInt64(secret))
                    }
                    _ = right.take()
                    self._context = secret
                } else {
                    self._context = 0
                }
            }

            @inlinable
            public func withBorrowedName<ReturnType>(
                body: (mach_port_name_t) -> ReturnType
            ) -> ReturnType {
                return body(_name)
            }

            deinit {
                let name = Right.Name(rawValue: _name)
                if RightType.self == ReceiveRight.self {
                    precondition(
                        _name != (0xFFFF_FFFF as mach_port_name_t),
                        "Receive rights cannot be dead names"
                    )
                    _ = Right.Receive(unchecked: name, context: UInt64(_context))
                } else if RightType.self == SendOnceRight.self {
                    _ = Right.Send.Once(unchecked: name)
                } else {
                    assert(RightType.self == SendRight.self)
                    _ = Right.Send(unchecked: name)
                }
            }
        }

        public enum PortRightError: Swift.Error {
            case deadName
        }

        @frozen
        public struct ReceiveRight: MachPortRight {}

        @frozen
        public struct SendRight: MachPortRight {}

        @frozen
        public struct SendOnceRight: MachPortRight {}
    }

    @available(System 1.4.0, *)
    extension Mach.Port where RightType == Mach.ReceiveRight {
        @available(System 1.4.0, *)
        public init(name: mach_port_name_t, context: mach_port_context_t) {
            precondition(
                name != mach_port_name_t(MACH_PORT_NULL),
                "Mach.Port cannot be initialized with MACH_PORT_NULL"
            )
            self._name = name
            self._context = context
        }

        @available(System 1.4.0, *)
        public init() {
            let storage = _machRequire { () throws(Right.Error) in
                UInt32(try Right.Receive().take())
            }

            self.init(name: storage)
        }

        @available(System 1.4.0, *)
        public consuming func relinquish() -> (name: mach_port_name_t, context: mach_port_context_t) {
            let destructured = (name: _name, context: _context)
            discard self
            return destructured
        }

        @available(System 1.4.0, *)
        public consuming func unguardAndRelinquish() -> mach_port_name_t {
            let (name, context) = self.relinquish()
            var right = Right.Receive(
                unchecked: Right.Name(rawValue: name),
                context: UInt64(context)
            )
            _machRequire { () throws(Right.Error) in try right.removeGuard() }
            _ = right.take()
            return name
        }

        @inlinable
        @available(System 1.4.0, *)
        public func withBorrowedName<ReturnType>(
            body: (mach_port_name_t, mach_port_context_t) -> ReturnType
        ) -> ReturnType {
            return body(_name, _context)
        }

        @available(System 1.4.0, *)
        public func makeSendOnceRight() -> Mach.Port<Mach.SendOnceRight> {
            let newRight = _machRequire { () throws(Right.Error) in
                try Right.Receive.borrow(Right.Name(rawValue: _name)) { receive throws(Right.Error) in
                    UInt32(try Right.Send.Once(to: receive).take())
                }
            }

            return Mach.Port(name: newRight)
        }

        @available(System 1.4.0, *)
        public func makeSendRight() -> Mach.Port<Mach.SendRight> {
            let newRight = _machRequire { () throws(Right.Error) in
                try Right.Receive.borrow(Right.Name(rawValue: _name)) { receive throws(Right.Error) in
                    UInt32(try Right.Send(to: receive).take())
                }
            }

            return Mach.Port(name: newRight)
        }

        @available(System 1.4.0, *)
        public var makeSendCount: mach_port_mscount_t {
            get {
                _machRequire { () throws(Right.Error) in
                    try Right.Receive.borrow(Right.Name(rawValue: _name)) { receive throws(Right.Error) in
                        try receive.makeSendCount()
                    }
                }
            }

            set {
                _machRequire { () throws(Right.Error) in
                    try Right.Receive.borrow(Right.Name(rawValue: _name)) { receive throws(Right.Error) in
                        try receive.setMakeSendCount(newValue)
                    }
                }
            }
        }
    }

    @available(System 1.4.0, *)
    extension Mach.Port where RightType == Mach.SendRight {
        @available(System 1.4.0, *)
        public consuming func relinquish() -> mach_port_name_t {
            let name = _name
            discard self
            return name
        }

        @available(System 1.4.0, *)
        public func copySendRight() throws -> Mach.Port<Mach.SendRight> {
            do throws(Right.Error) {
                let newRight = try Right.Send.borrow(Right.Name(rawValue: _name)) { send throws(Right.Error) in
                    UInt32(try send.copy().take())
                }
                return Mach.Port(name: newRight)
            } catch {
                if error == .deadName || error == .invalidName {
                    throw Mach.PortRightError.deadName
                }
                preconditionFailure(error.description)
            }
        }
    }

    @available(System 1.4.0, *)
    extension Mach.Port where RightType == Mach.SendOnceRight {
        @available(System 1.4.0, *)
        public consuming func relinquish() -> mach_port_name_t {
            let name = _name
            discard self
            return name
        }
    }

#endif
