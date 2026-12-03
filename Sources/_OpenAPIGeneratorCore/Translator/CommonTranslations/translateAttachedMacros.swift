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
extension Declaration {

    /// Returns the declaration with the provided macros attached.
    /// - Parameter macros: The macros to attach.
    /// - Returns: The declaration, unchanged if `macros` is empty.
    func attaching(_ macros: [AttachedMacro]) -> Self {
        guard !macros.isEmpty else { return self }
        return .attributed(macros.map(AttributeDescription.init), self)
    }
}

extension AttributeDescription {

    /// Creates an attribute from an attached macro.
    /// - Parameter macro: The attached macro.
    init(_ macro: AttachedMacro) {
        self.init(name: macro.name, arguments: macro.arguments.map { .init(label: $0.label, value: $0.value) })
    }
}
