//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A descriptor representing a Swift typealias declaration.
public struct TypealiasDescriptor: Sendable {
    let storage: _TypealiasStorage

    /// Creates a typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - comment: An optional documentation comment for the alias.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    public init(
        _ name: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
    ) {
        storage = _TypealiasStorage(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            identifier: name,
            genericParameters: genericParameters,
            assignedType: assignedType,
        )
    }

    /// Creates a typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - comment: An optional documentation comment for the alias.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    public init(
        _ name: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
    ) {
        storage = _TypealiasStorage(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            identifier: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedType),
        )
    }

    init(copying descriptor: _TypealiasStorage) {
        self.storage = descriptor
    }
}

extension TypealiasDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(expression)]
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(expression)]
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(expression)]
    }
}
