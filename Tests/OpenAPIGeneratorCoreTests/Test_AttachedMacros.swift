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
import XCTest
import Yams
@testable import _OpenAPIGeneratorCore

final class Test_AttachedMacros: Test_Core {

    func testDecodingEmpty() throws {
        XCTAssertEqual(try YAMLDecoder().decode(AttachedMacros.self, from: "{}"), AttachedMacros())
        XCTAssertEqual(
            try YAMLDecoder().decode(AttachedMacros.self, from: "components: {}"),
            AttachedMacros(components: .init())
        )
    }

    func testDecodingAllTargets() throws {
        let attachedMacros = try YAMLDecoder()
            .decode(
                AttachedMacros.self,
                from: """
                    components:
                      schemas:
                        - filter: "^Schema$"
                          macros: [{name: Schema}]
                      parameters:
                        - filter: "^Parameter$"
                          macros: [{name: Parameter}]
                      requestBodies:
                        - filter: "^RequestBody$"
                          macros: [{name: RequestBody}]
                      responses:
                        - filter: "^Response$"
                          macros: [{name: Response}]
                      headers:
                        - filter: "^Header$"
                          macros: [{name: Header}]
                    operations:
                      - filter: "^createPet$"
                        operation: [{name: Operation}]
                        input: [{name: Input}]
                        output: [{name: Output}]
                        clientMethod: [{name: ClientMethod}]
                      - filter: "^listPets$"
                    apiProtocol: [{name: APIProtocol}]
                    client: [{name: Client}]
                    server: [{name: Server}]
                    """
            )
        XCTAssertEqual(
            attachedMacros,
            AttachedMacros(
                components: .init(
                    schemas: [.init(filter: .regex("^Schema$"), macros: [.init(name: "Schema")])],
                    parameters: [.init(filter: .regex("^Parameter$"), macros: [.init(name: "Parameter")])],
                    requestBodies: [.init(filter: .regex("^RequestBody$"), macros: [.init(name: "RequestBody")])],
                    responses: [.init(filter: .regex("^Response$"), macros: [.init(name: "Response")])],
                    headers: [.init(filter: .regex("^Header$"), macros: [.init(name: "Header")])]
                ),
                operations: [
                    .init(
                        filter: .regex("^createPet$"),
                        operation: [.init(name: "Operation")],
                        input: [.init(name: "Input")],
                        output: [.init(name: "Output")],
                        clientMethod: [.init(name: "ClientMethod")]
                    ), .init(filter: .regex("^listPets$")),
                ],
                apiProtocol: [.init(name: "APIProtocol")],
                client: [.init(name: "Client")],
                server: [.init(name: "Server")]
            )
        )
    }

    func testDecodingRulesWithoutFilter() throws {
        let attachedMacros = try YAMLDecoder()
            .decode(
                AttachedMacros.self,
                from: """
                    components:
                      schemas:
                        - macros: [{name: Schema}]
                    operations:
                      - input: [{name: Input}]
                    """
            )
        XCTAssertEqual(
            attachedMacros,
            AttachedMacros(
                components: .init(schemas: [.init(macros: [.init(name: "Schema")])]),
                operations: [.init(input: [.init(name: "Input")])]
            )
        )
    }

    func testDecodingMacros() throws {
        let macros = try YAMLDecoder()
            .decode(
                [AttachedMacro].self,
                from: #"""
                    - name: Mockable
                    - name: Module.Macro
                      arguments: []
                    - name: DependencyClientWrapper
                      arguments:
                        - label: name
                          value: '"PetStoreClient"'
                        - label: mode
                          value: .live
                        - value: Foo.self
                        - value: 42
                        - value: true
                    """#
            )
        XCTAssertEqual(
            macros,
            [
                .init(name: "Mockable"), .init(name: "Module.Macro"),
                .init(
                    name: "DependencyClientWrapper",
                    arguments: [
                        .init(label: "name", value: #""PetStoreClient""#), .init(label: "mode", value: ".live"),
                        .init(value: "Foo.self"), .init(value: "42"), .init(value: "true"),
                    ]
                ),
            ]
        )
    }

    func testDecodingIgnoresUnknownKeys() throws {
        let attachedMacros = try YAMLDecoder()
            .decode(
                AttachedMacros.self,
                from: """
                    future: [{name: A}]
                    components:
                      examples: []
                      schemas:
                        - filter: ^Pet$
                          macros: [{name: Schema, future: true}]
                          future: true
                    operations:
                      - filter: ^createPet$
                        input: [{name: Input, arguments: [{label: x, value: '1', future: true}]}]
                        future: [{name: A}]
                    """
            )
        XCTAssertEqual(
            attachedMacros,
            AttachedMacros(
                components: .init(schemas: [.init(filter: .regex("^Pet$"), macros: [.init(name: "Schema")])]),
                operations: [
                    .init(
                        filter: .regex("^createPet$"),
                        input: [.init(name: "Input", arguments: [.init(label: "x", value: "1")])]
                    )
                ]
            )
        )
    }

    func testDecodingRulesWithoutMacros() throws {
        let attachedMacros = try YAMLDecoder()
            .decode(
                AttachedMacros.self,
                from: """
                    components:
                      schemas:
                        - filter: ^Pet$
                    operations:
                      - filter: ^createPet$
                    """
            )
        XCTAssertEqual(
            attachedMacros,
            AttachedMacros(
                components: .init(schemas: [.init(filter: .regex("^Pet$"))]),
                operations: [.init(filter: .regex("^createPet$"))]
            )
        )
        XCTAssertEqual(AttachedMacros.macros(in: attachedMacros.components.schemas, matching: "Pet"), [])
    }

    func testDecodingErrors() throws {
        let invalidConfigs = [
            // Missing required keys.
            "apiProtocol: [{arguments: []}]",
            // Invalid regular expressions.
            "components: {schemas: [{filter: '(', macros: [{name: A}]}]}",
            "operations: [{filter: '[', input: [{name: A}]}]",
            // Invalid macro names.
            "apiProtocol: [{name: '@Mockable'}]", "apiProtocol: [{name: [{name: A}]}]",
            // Macros that aren't objects.
            "apiProtocol: [A]",
            // Arguments without a value.
            "apiProtocol: [{name: A, arguments: [{label: x}]}]",
            // Wrong types.
            "apiProtocol: A", "operations: {filter: A}",
        ]
        for yaml in invalidConfigs {
            XCTAssertThrowsError(try YAMLDecoder().decode(AttachedMacros.self, from: yaml), yaml)
        }
    }

    func testDecodingErrorMessages() throws {
        func message(_ yaml: String) -> String? {
            do {
                _ = try YAMLDecoder().decode(AttachedMacros.self, from: yaml)
                return nil
            } catch DecodingError.dataCorrupted(let context) { return context.debugDescription } catch {
                return "\(error)"
            }
        }
        XCTAssertEqual(
            message("apiProtocol: [{name: '@Mockable'}]"),
            "Invalid macro name '@Mockable'. Provide the name without the leading '@', for example 'Mockable'."
        )
        XCTAssertEqual(
            message("components: {schemas: [{filter: '(', macros: [{name: A}]}]}")?
                .hasPrefix("Invalid regular expression '('"),
            true
        )
    }

    func testEncodingRoundTrip() throws {
        let attachedMacros = AttachedMacros(
            components: .init(schemas: [.init(filter: .regex(".*"), macros: [.init(name: "A")])]),
            operations: [.init(filter: .regex("^createPet$"), input: [.init(name: "B")])],
            apiProtocol: [.init(name: "C", arguments: [.init(label: "name", value: #""x""#), .init(value: ".live")])]
        )
        let encoded = try YAMLEncoder().encode(attachedMacros)
        XCTAssertEqual(try YAMLDecoder().decode(AttachedMacros.self, from: encoded), attachedMacros)
    }

    func testEncodingRoundTripWithoutFilter() throws {
        let attachedMacros = AttachedMacros(
            components: .init(schemas: [.init(macros: [.init(name: "A")])]),
            operations: [.init(input: [.init(name: "B")])]
        )
        let encoded = try YAMLEncoder().encode(attachedMacros)
        XCTAssertFalse(encoded.contains("filter"), encoded)
        XCTAssertEqual(try YAMLDecoder().decode(AttachedMacros.self, from: encoded), attachedMacros)
    }

    func testMatching() {
        XCTAssertTrue(AttachedMacros.matches(.regex(".*"), "Pet"))
        XCTAssertTrue(AttachedMacros.matches(.regex(".*"), ""))
        XCTAssertTrue(AttachedMacros.matches(.regex("Pet"), "PetOwner"))
        XCTAssertTrue(AttachedMacros.matches(.regex("Owner"), "PetOwner"))
        XCTAssertFalse(AttachedMacros.matches(.regex("^Pet$"), "PetOwner"))
        XCTAssertTrue(AttachedMacros.matches(.regex("^Pet$"), "Pet"))
        XCTAssertFalse(AttachedMacros.matches(.regex("^pet$"), "Pet"))
        XCTAssertTrue(AttachedMacros.matches(.regex("(?i)^pet$"), "Pet"))
        XCTAssertTrue(AttachedMacros.matches(.regex("^pet-store$"), "pet-store"))
        XCTAssertTrue(AttachedMacros.matches(.regex(#"^get/pets/\{petId\}$"#), "get/pets/{petId}"))
        XCTAssertTrue(AttachedMacros.matches(.regex("^Pét$"), "Pét"))
        XCTAssertFalse(AttachedMacros.matches(.regex("("), "("))
        XCTAssertTrue(AttachedMacros.matches(.all, "Pet"))
        XCTAssertTrue(AttachedMacros.matches(.all, ""))
    }

    func testComponentRules() {
        let rules: [AttachedMacros.ComponentRule] = [
            .init(filter: .regex(".*"), macros: [.init(name: "A")]),
            .init(filter: .regex("^Pet$"), macros: [.init(name: "B")]),
            .init(filter: .regex("Pet"), macros: [.init(name: "A"), .init(name: "C")]),
            .init(macros: [.init(name: "D")]),
        ]
        XCTAssertEqual(AttachedMacros.macros(in: rules, matching: "Pet").map(\.name), ["A", "B", "A", "C", "D"])
        XCTAssertEqual(AttachedMacros.macros(in: rules, matching: "PetOwner").map(\.name), ["A", "A", "C", "D"])
        XCTAssertEqual(AttachedMacros.macros(in: rules, matching: "Owner").map(\.name), ["A", "D"])
        XCTAssertEqual(AttachedMacros.macros(in: [], matching: "Pet"), [])
    }

    func testDuplicateMacrosAreKept() {
        let a = AttachedMacro(name: "A")
        let rules: [AttachedMacros.ComponentRule] = [
            .init(filter: .regex(".*"), macros: [a, a]), .init(filter: .regex(".*"), macros: [a]),
        ]
        XCTAssertEqual(AttachedMacros.macros(in: rules, matching: "Pet"), [a, a, a])
    }

    func testOperationRules() {
        let attachedMacros = AttachedMacros(operations: [
            .init(
                filter: .regex("^create"),
                operation: [.init(name: "Operation")],
                input: [.init(name: "Input")],
                output: [.init(name: "Output")],
                clientMethod: [.init(name: "ClientMethod")]
            ), .init(filter: .regex("Pet$"), input: [.init(name: "Input"), .init(name: "PetInput")]),
            .init(output: [.init(name: "AllOutput")]),
        ])
        XCTAssertEqual(attachedMacros.macros(for: \.operation, operationID: "createPet").map(\.name), ["Operation"])
        XCTAssertEqual(
            attachedMacros.macros(for: \.input, operationID: "createPet").map(\.name),
            ["Input", "Input", "PetInput"]
        )
        XCTAssertEqual(
            attachedMacros.macros(for: \.output, operationID: "createPet").map(\.name),
            ["Output", "AllOutput"]
        )
        XCTAssertEqual(
            attachedMacros.macros(for: \.clientMethod, operationID: "createPet").map(\.name),
            ["ClientMethod"]
        )
        XCTAssertEqual(attachedMacros.macros(for: \.input, operationID: "getPet").map(\.name), ["Input", "PetInput"])
        XCTAssertEqual(attachedMacros.macros(for: \.output, operationID: "getPet").map(\.name), ["AllOutput"])
        XCTAssertEqual(attachedMacros.macros(for: \.input, operationID: "listPets").map(\.name), [])
    }

    func testAttributeFromMacro() {
        XCTAssertEqual(AttributeDescription(AttachedMacro(name: "Mockable")), .init(name: "Mockable"))
        XCTAssertEqual(
            AttributeDescription(
                AttachedMacro(
                    name: "Foo",
                    arguments: [
                        .init(label: "name", value: #""Pet""#), .init(value: "1"), .init(label: "mode", value: ".live"),
                        .init(value: "Foo.self"),
                    ]
                )
            ),
            .init(
                name: "Foo",
                arguments: [
                    .init(label: "name", value: #""Pet""#), .init(value: "1"), .init(label: "mode", value: ".live"),
                    .init(value: "Foo.self"),
                ]
            )
        )
    }

    func testAttaching() {
        let declaration = Declaration.struct(.init(name: "Pet"))
        XCTAssertEqual(declaration.attaching([]), declaration)
        XCTAssertEqual(declaration.attaching([.init(name: "A")]), .attributed([.init(name: "A")], declaration))
        XCTAssertEqual(
            declaration.attaching([.init(name: "A"), .init(name: "B")]),
            .attributed([.init(name: "A"), .init(name: "B")], declaration)
        )
    }

    func testAttributedDeclarationPassesThrough() {
        var declaration = Declaration.attributed([.init(name: "A")], .struct(.init(name: "Pet")))
        XCTAssertEqual(declaration.name, "Pet")
        XCTAssertTrue(declaration.isBoxable)
        XCTAssertNil(declaration.accessModifier)
        declaration.accessModifier = .public
        XCTAssertEqual(
            declaration,
            .attributed([.init(name: "A")], .struct(.init(accessModifier: .public, name: "Pet")))
        )
    }
}
