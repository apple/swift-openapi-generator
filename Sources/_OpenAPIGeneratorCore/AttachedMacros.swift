//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftOpenAPIGenerator open source project
//
// Copyright (c) 2026 Apple Inc. and the SwiftOpenAPIGenerator project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftOpenAPIGenerator project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//
import Foundation

/// Macros to attach to generated declarations.
public struct AttachedMacros: Sendable, Equatable {

    /// Rules for declarations generated from the components section.
    public var components: Components

    /// Rules for declarations generated for each operation.
    public var operations: [OperationRule]

    /// Macros attached to the `APIProtocol` protocol.
    public var apiProtocol: [AttachedMacro]

    /// Macros attached to the `Client` struct.
    public var client: [AttachedMacro]

    /// Macros attached to the `registerHandlers` method.
    public var server: [AttachedMacro]

    /// Creates a new instance.
    /// - Parameters:
    ///   - components: Rules for declarations generated from the components section.
    ///   - operations: Rules for declarations generated for each operation.
    ///   - apiProtocol: Macros attached to the `APIProtocol` protocol.
    ///   - client: Macros attached to the `Client` struct.
    ///   - server: Macros attached to the `registerHandlers` method.
    public init(
        components: Components = .init(),
        operations: [OperationRule] = [],
        apiProtocol: [AttachedMacro] = [],
        client: [AttachedMacro] = [],
        server: [AttachedMacro] = []
    ) {
        self.components = components
        self.operations = operations
        self.apiProtocol = apiProtocol
        self.client = client
        self.server = server
    }

    /// The declarations a rule applies to.
    public enum Filter: Sendable, Equatable {

        /// Matches every declaration.
        case all

        /// Matches the declarations whose OpenAPI name contains a match for the case-sensitive regular expression.
        case regex(String)
    }

    /// Rules for declarations generated from the components section.
    public struct Components: Sendable, Equatable {

        /// Rules for `Components.Schemas`.
        public var schemas: [ComponentRule]

        /// Rules for `Components.Parameters`.
        public var parameters: [ComponentRule]

        /// Rules for `Components.RequestBodies`.
        public var requestBodies: [ComponentRule]

        /// Rules for `Components.Responses`.
        public var responses: [ComponentRule]

        /// Rules for `Components.Headers`.
        public var headers: [ComponentRule]

        /// Creates a new instance.
        /// - Parameters:
        ///   - schemas: Rules for `Components.Schemas`.
        ///   - parameters: Rules for `Components.Parameters`.
        ///   - requestBodies: Rules for `Components.RequestBodies`.
        ///   - responses: Rules for `Components.Responses`.
        ///   - headers: Rules for `Components.Headers`.
        public init(
            schemas: [ComponentRule] = [],
            parameters: [ComponentRule] = [],
            requestBodies: [ComponentRule] = [],
            responses: [ComponentRule] = [],
            headers: [ComponentRule] = []
        ) {
            self.schemas = schemas
            self.parameters = parameters
            self.requestBodies = requestBodies
            self.responses = responses
            self.headers = headers
        }
    }

    /// A rule that attaches macros to the components that match a filter.
    public struct ComponentRule: Sendable, Equatable {

        /// The components the rule applies to, matched against the OpenAPI name of the component.
        public var filter: Filter

        /// Macros attached to the matched components.
        public var macros: [AttachedMacro]

        /// Creates a new instance.
        /// - Parameters:
        ///   - filter: The components the rule applies to, matched against the OpenAPI name of the component.
        ///   - macros: Macros attached to the matched components.
        public init(filter: Filter = .all, macros: [AttachedMacro] = []) {
            self.filter = filter
            self.macros = macros
        }
    }

    /// A rule that attaches macros to the declarations of the operations that match a filter.
    public struct OperationRule: Sendable, Equatable {

        /// The operations the rule applies to, matched against the operation identifier.
        public var filter: Filter

        /// Macros attached to the `Operations.<Op>` namespace.
        public var operation: [AttachedMacro]

        /// Macros attached to `Operations.<Op>.Input`.
        public var input: [AttachedMacro]

        /// Macros attached to `Operations.<Op>.Output`.
        public var output: [AttachedMacro]

        /// Macros attached to the `Client` method of the operation.
        public var clientMethod: [AttachedMacro]

        /// Creates a new instance.
        /// - Parameters:
        ///   - filter: The operations the rule applies to, matched against the operation identifier.
        ///   - operation: Macros attached to the `Operations.<Op>` namespace.
        ///   - input: Macros attached to `Operations.<Op>.Input`.
        ///   - output: Macros attached to `Operations.<Op>.Output`.
        ///   - clientMethod: Macros attached to the `Client` method of the operation.
        public init(
            filter: Filter = .all,
            operation: [AttachedMacro] = [],
            input: [AttachedMacro] = [],
            output: [AttachedMacro] = [],
            clientMethod: [AttachedMacro] = []
        ) {
            self.filter = filter
            self.operation = operation
            self.input = input
            self.output = output
            self.clientMethod = clientMethod
        }
    }
}

/// A macro, with optional arguments, attached to a generated declaration.
public struct AttachedMacro: Sendable, Equatable {

    /// The name of the macro, without the leading `@`.
    public var name: String

    /// The arguments of the macro, emitted in a parenthesized list when not empty.
    public var arguments: [Argument]

    /// Creates a new instance.
    /// - Parameters:
    ///   - name: The name of the macro, without the leading `@`.
    ///   - arguments: The arguments of the macro.
    public init(name: String, arguments: [Argument] = []) {
        self.name = name
        self.arguments = arguments
    }

    /// An argument of an attached macro.
    public struct Argument: Sendable, Equatable {

        /// The label of the argument, if any.
        public var label: String?

        /// The value of the argument, as Swift source emitted verbatim.
        public var value: String

        /// Creates a new instance.
        /// - Parameters:
        ///   - label: The label of the argument, if any.
        ///   - value: The value of the argument, as Swift source emitted verbatim.
        public init(label: String? = nil, value: String) {
            self.label = label
            self.value = value
        }
    }
}

extension AttachedMacros {

    /// Returns the macros of the rules that match the provided name, in rule order.
    /// - Parameters:
    ///   - rules: The rules to evaluate.
    ///   - name: The OpenAPI name to match.
    /// - Returns: The matching macros.
    static func macros(in rules: [ComponentRule], matching name: String) -> [AttachedMacro] {
        rules.filter { matches($0.filter, name) }.flatMap(\.macros)
    }

    /// Returns the macros of the operation rules that match the provided operation identifier, in rule order.
    /// - Parameters:
    ///   - target: The target within each matching rule.
    ///   - operationID: The operation identifier to match.
    /// - Returns: The matching macros.
    func macros(for target: KeyPath<OperationRule, [AttachedMacro]>, operationID: String) -> [AttachedMacro] {
        operations.filter { Self.matches($0.filter, operationID) }.flatMap { $0[keyPath: target] }
    }

    /// Returns whether the filter matches the provided name.
    /// - Parameters:
    ///   - filter: The filter.
    ///   - name: The name to match.
    /// - Returns: `true` if the filter matches all names, or its regular expression matches anywhere in the name;
    ///   `false` otherwise, including when the regular expression is invalid.
    static func matches(_ filter: Filter, _ name: String) -> Bool {
        switch filter {
        case .all: return true
        case .regex(let pattern):
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
            return regex.firstMatch(in: name, range: NSRange(name.startIndex..., in: name)) != nil
        }
    }
}

extension AttachedMacros: Codable {
    enum CodingKeys: String, CaseIterable, CodingKey {
        case components
        case operations
        case apiProtocol
        case client
        case server
    }

    /// Creates a new instance by decoding from the given decoder.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the data is invalid.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            components: try container.decodeIfPresent(Components.self, forKey: .components) ?? .init(),
            operations: try container.decodeIfPresent([OperationRule].self, forKey: .operations) ?? [],
            apiProtocol: try container.decodeIfPresent([AttachedMacro].self, forKey: .apiProtocol) ?? [],
            client: try container.decodeIfPresent([AttachedMacro].self, forKey: .client) ?? [],
            server: try container.decodeIfPresent([AttachedMacro].self, forKey: .server) ?? []
        )
    }
}

extension AttachedMacros.Components: Codable {
    enum CodingKeys: String, CaseIterable, CodingKey {
        case schemas
        case parameters
        case requestBodies
        case responses
        case headers
    }

    /// Creates a new instance by decoding from the given decoder.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the data is invalid.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        typealias Rules = [AttachedMacros.ComponentRule]
        self.init(
            schemas: try container.decodeIfPresent(Rules.self, forKey: .schemas) ?? [],
            parameters: try container.decodeIfPresent(Rules.self, forKey: .parameters) ?? [],
            requestBodies: try container.decodeIfPresent(Rules.self, forKey: .requestBodies) ?? [],
            responses: try container.decodeIfPresent(Rules.self, forKey: .responses) ?? [],
            headers: try container.decodeIfPresent(Rules.self, forKey: .headers) ?? []
        )
    }
}

extension AttachedMacros.ComponentRule: Codable {
    enum CodingKeys: String, CaseIterable, CodingKey {
        case filter
        case macros
    }

    /// Creates a new instance by decoding from the given decoder.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the data is invalid.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            filter: try container.decodeIfPresent(AttachedMacros.Filter.self, forKey: .filter) ?? .all,
            macros: try container.decodeIfPresent([AttachedMacro].self, forKey: .macros) ?? []
        )
    }

    /// Encodes this value into the given encoder.
    ///
    /// The filter is omitted when it matches all components.
    /// - Parameter encoder: The encoder to write data to.
    /// - Throws: An error if encoding fails.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if filter != .all { try container.encode(filter, forKey: .filter) }
        try container.encode(macros, forKey: .macros)
    }
}

extension AttachedMacros.OperationRule: Codable {
    enum CodingKeys: String, CaseIterable, CodingKey {
        case filter
        case operation
        case input
        case output
        case clientMethod
    }

    /// Creates a new instance by decoding from the given decoder.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the data is invalid.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            filter: try container.decodeIfPresent(AttachedMacros.Filter.self, forKey: .filter) ?? .all,
            operation: try container.decodeIfPresent([AttachedMacro].self, forKey: .operation) ?? [],
            input: try container.decodeIfPresent([AttachedMacro].self, forKey: .input) ?? [],
            output: try container.decodeIfPresent([AttachedMacro].self, forKey: .output) ?? [],
            clientMethod: try container.decodeIfPresent([AttachedMacro].self, forKey: .clientMethod) ?? []
        )
    }

    /// Encodes this value into the given encoder.
    ///
    /// The filter is omitted when it matches all operations.
    /// - Parameter encoder: The encoder to write data to.
    /// - Throws: An error if encoding fails.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if filter != .all { try container.encode(filter, forKey: .filter) }
        try container.encode(operation, forKey: .operation)
        try container.encode(input, forKey: .input)
        try container.encode(output, forKey: .output)
        try container.encode(clientMethod, forKey: .clientMethod)
    }
}

extension AttachedMacro: Codable {
    enum CodingKeys: String, CaseIterable, CodingKey {
        case name
        case arguments
    }

    /// Creates a new instance by decoding from the given decoder.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the data is invalid.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            name: try Self.validatedName(
                try container.decode(String.self, forKey: .name),
                codingPath: container.codingPath + [CodingKeys.name]
            ),
            arguments: try container.decodeIfPresent([Argument].self, forKey: .arguments) ?? []
        )
    }

    /// Encodes this value into the given encoder.
    /// - Parameter encoder: The encoder to write data to.
    /// - Throws: An error if encoding fails.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        if !arguments.isEmpty { try container.encode(arguments, forKey: .arguments) }
    }

    /// Returns the name if it's valid.
    /// - Parameters:
    ///   - name: The macro name.
    ///   - codingPath: The coding path used in the error.
    /// - Returns: The validated name.
    /// - Throws: An error if the name starts with `@`.
    private static func validatedName(_ name: String, codingPath: [any CodingKey]) throws -> String {
        guard !name.hasPrefix("@") else {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: codingPath,
                    debugDescription:
                        "Invalid macro name '\(name)'. Provide the name without the leading '@', for example 'Mockable'."
                )
            )
        }
        return name
    }
}

extension AttachedMacro.Argument: Codable {
    enum CodingKeys: String, CaseIterable, CodingKey {
        case label
        case value
    }

    /// Creates a new instance by decoding from the given decoder.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the data is invalid.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            label: try container.decodeIfPresent(String.self, forKey: .label),
            value: try container.decode(String.self, forKey: .value)
        )
    }
}

extension AttachedMacros.Filter: Codable {

    /// Creates a new instance by decoding from the given decoder.
    ///
    /// A filter is written as a regular expression. Omit the filter to match all declarations.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: An error if the value isn't a valid regular expression.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let pattern = try container.decode(String.self)
        do { _ = try NSRegularExpression(pattern: pattern) } catch {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid regular expression '\(pattern)': \(error)"
            )
        }
        self = .regex(pattern)
    }

    /// Encodes this value into the given encoder.
    ///
    /// The `all` filter is encoded as `".*"`. Rules omit it, so that it's only encoded on its own.
    /// - Parameter encoder: The encoder to write data to.
    /// - Throws: An error if encoding fails.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .all: try container.encode(".*")
        case .regex(let pattern): try container.encode(pattern)
        }
    }
}
