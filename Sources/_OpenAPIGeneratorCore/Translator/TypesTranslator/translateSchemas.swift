//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftOpenAPIGenerator open source project
//
// Copyright (c) 2023 Apple Inc. and the SwiftOpenAPIGenerator project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftOpenAPIGenerator project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//
import OpenAPIKit

extension TypesFileTranslator {

    /// Returns a list of declarations for the provided schema, defined in the
    /// OpenAPI document under the specified component key.
    ///
    /// The last declaration is the type declaration for the schema.
    /// - Parameters:
    ///   - componentKey: The key for the schema, specified in the OpenAPI
    ///   document.
    ///   - schema: The schema to translate to a Swift type.
    ///   - isMultipartContent: A Boolean value indicating whether the schema defines multipart parts.
    ///   - attachedMacros: The macros to attach to the declared type.
    /// - Returns: A list of declarations. Returns a single element in the list
    /// if only the type for the schema needs to be declared. Returns an empty
    /// list if the specified schema is unsupported. Returns multiple elements
    /// if the specified schema contains unnamed types that need to be declared
    /// inline.
    /// - Throws: An error if there is an issue during the matching process.
    func translateSchema(
        componentKey: OpenAPI.ComponentKey,
        schema: JSONSchema,
        isMultipartContent: Bool,
        attachedMacros: [AttachedMacro] = []
    ) throws -> [Declaration] {
        guard try validateSchemaIsSupported(schema, foundIn: "#/components/schemas/\(componentKey.rawValue)") else {
            return []
        }
        let typeName = typeAssigner.typeName(for: (componentKey, schema))
        return try translateSchema(
            typeName: typeName,
            schema: schema,
            overrides: .none,
            isMultipartContent: isMultipartContent,
            attachedMacros: attachedMacros
        )
    }

    /// Returns a declaration of the namespace that contains all the reusable
    /// schema definitions.
    /// - Parameters:
    ///   - schemas: The schemas from the OpenAPI document.
    ///   - multipartSchemaNames: The names of schemas used as root multipart content.
    /// - Returns: A declaration of the schemas namespace in the parent
    /// components namespace.
    /// - Throws: An error if there is an issue during schema translation.
    func translateSchemas(
        _ schemas: OpenAPI.ComponentDictionary<JSONSchema>,
        multipartSchemaNames: Set<OpenAPI.ComponentKey>
    ) throws -> Declaration {
        let decls: [Declaration] = try schemas.flatMap { key, value in
            try translateSchema(
                componentKey: key,
                schema: value,
                isMultipartContent: multipartSchemaNames.contains(key),
                attachedMacros: AttachedMacros.macros(
                    in: config.attachedMacros.components.schemas,
                    matching: key.rawValue
                )
            )
        }
        try emitDuplicateTypeNameDiagnostic(in: decls)
        let declsWithBoxingApplied = try boxRecursiveTypes(decls)
        let componentsSchemasEnum = Declaration.commentable(
            JSONSchema.sectionComment(),
            .enum(
                accessModifier: config.access,
                name: Constants.Components.Schemas.namespace,
                members: declsWithBoxingApplied
            )
        )
        return componentsSchemasEnum
    }

    /// Emits an error when multiple top-level schema declarations have the same generated Swift type name.
    /// - Parameter declarations: The declarations generated in the `Components.Schemas` namespace.
    /// - Throws: An error if the diagnostic collector throws while receiving the collision diagnostic.
    private func emitDuplicateTypeNameDiagnostic(in declarations: [Declaration]) throws {
        var observedNames: Set<String> = []
        var duplicateNames: Set<String> = []
        for name in declarations.compactMap(\.name) where !observedNames.insert(name).inserted {
            duplicateNames.insert(name)
        }
        guard !duplicateNames.isEmpty else { return }

        let nameList = duplicateNames.sorted().map { "'\($0)'" }.joined(separator: ", ")
        try diagnostics.emit(
            .error(
                message: "Multiple schemas in '#/components/schemas' map to the same generated Swift type names "
                    + "\(nameList), which is not supported. Use the 'defensive' naming strategy or add "
                    + "'nameOverrides' entries so every schema generates a unique name.",
                context: ["names": nameList]
            )
        )
    }
}
