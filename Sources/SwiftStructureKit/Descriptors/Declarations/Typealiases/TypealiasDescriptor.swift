//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A descriptor representing a Swift typealias declaration.
public struct TypealiasDescriptor: Sendable {
    /// A comment applied the typealias.
    public let comment: DocCommentDescriptor?

    /// The access level modifier specified for the alias, if any.
    public let accessModifier: AccessModifierDescriptor?

    /// The attributes applied to the typealias.
    public let attributes: [AttributeDescriptor]

    /// The alias name.
    public let name: String

    /// The generic parameters declared by the alias (`typealias Pair<T> = (T, T)`).
    public let genericParameters: [GenericParameterDescriptor]

    /// The type this alias refers to.
    public let assignedType: TypeComposition
}

public extension TypealiasDescriptor {
    /// Creates a typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    init(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
        comment: DocCommentDescriptor? = nil,
    ) {
        self.init(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedType),
        )
    }

    /// Creates a typealias referring to a composition of types (`A & B`).
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedTypes: The types composed by the alias.
    ///   - comment: An optional documentation comment for the alias.
    init(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedTypes: [TypeReference],
        comment: DocCommentDescriptor? = nil,
    ) {
        self.init(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedTypes),
        )
    }

    /// Creates a typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    init(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
        comment: DocCommentDescriptor? = nil,
    ) {
        self.init(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: assignedType,
        )
    }
}

public extension DeclarationDescriptor {
    /// Creates a typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedType),
        ))
    }

    /// Creates a typealias referring to a composition of types (`A & B`).
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedTypes: The types composed by the alias.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedTypes: [TypeReference],
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedTypes),
        ))
    }

    /// Creates a typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: assignedType,
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedType),
        ))
    }

    /// Creates a typealias referring to a composition of types (`A & B`).
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedTypes: The types composed by the alias.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedTypes: [TypeReference],
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedTypes),
        ))
    }

    /// Creates a typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: assignedType,
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(expression)]
    }
}

public extension TopLevelDeclarationDescriptor {
    /// Creates a typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedType),
        ))
    }

    /// Creates a typealias referring to a composition of types (`A & B`).
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedTypes: The types composed by the alias.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedTypes: [TypeReference],
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedTypes),
        ))
    }

    /// Creates a typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - accessModifier: An optional access level modifier for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    ///   - comment: An optional documentation comment for the alias.
    static func `typealias`(
        _ name: String,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
        comment: DocCommentDescriptor? = nil,
    ) -> Self {
        Self.typealias(TypealiasDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            genericParameters: genericParameters,
            assignedType: assignedType,
        ))
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(expression)]
    }
}
