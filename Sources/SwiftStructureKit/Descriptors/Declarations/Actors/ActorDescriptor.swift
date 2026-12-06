//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A descriptor representing an actor declaration.
///
/// > Grammar:
/// > As described by The Swift Programming Language – "Summary of the Grammar" – [Grammar of an actor declaration](https://docs.swift.org/latest/documentation/the-swift-programming-language/summaryofthegrammar#:~:text=Grammar%20of%20an%20actor%20declaration)
public struct ActorDescriptor: Sendable {
    /// The documentation comment attached to the actor declaration, if any.
    public let comment: DocCommentDescriptor?

    /// The access level modifier specified for the actor, if any.
    public let accessModifier: AccessModifierDescriptor?

    /// The attributes applied to the actor.
    public let attributes: [AttributeDescriptor]

    /// The name identifier of the actor.
    public let identifier: String

    /// The generic type parameters declared for the actor.
    public let genericParameters: [GenericParameterDescriptor]

    /// The generic `where` requirements declared by the actor.
    public let genericRequirements: [TypeConstraintDescriptor]

    /// The type and protocol conformances of the actor.
    public let conformances: [TypeReference]

    /// The member declarations contained within the actor.
    public let members: [ActorDeclarationDescriptor]

    /// Creates an actor descriptor.
    ///
    /// - Parameters:
    ///   - identifier: The name of the actor.
    ///   - comment: An optional documentation comment for the actor.
    ///   - accessModifier: An optional access level modifier for the actor.
    ///   - attributes: The attributes applied to the actor.
    ///   - genericParameters: The generic parameters associated with the actor.
    ///   - genericRequirements: The generic `where` requirements declared by the actor.
    ///   - conformances: The protocols the actor conforms to.
    ///   - members: The member declarations contained within the actor.
    public init(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        members: [ActorDeclarationDescriptor] = [],
    ) {
        self.comment = comment
        self.accessModifier = accessModifier
        self.attributes = attributes
        self.identifier = identifier
        self.genericParameters = genericParameters
        self.genericRequirements = genericRequirements
        self.conformances = conformances
        self.members = members
    }

    /// Creates an actor descriptor.
    ///
    /// - Parameters:
    ///   - identifier: The name of the actor.
    ///   - comment: An optional documentation comment for the actor.
    ///   - accessModifier: An optional access level modifier for the actor.
    ///   - attributes: The attributes applied to the actor.
    ///   - genericParameters: The generic parameters associated with the actor.
    ///   - genericRequirements: The generic `where` requirements declared by the actor.
    ///   - conformances: The protocols the actor conforms to.
    ///   - members: The member declarations contained within the actor.
    public init(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ActorDeclarationBuilder members: () -> [ActorDeclarationDescriptor],
    ) {
        self.init(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members(),
        )
    }
}

public extension DeclarationDescriptor {
    /// Creates an actor descriptor.
    ///
    /// - Parameters:
    ///   - identifier: The name of the actor.
    ///   - comment: An optional documentation comment for the actor.
    ///   - accessModifier: An optional access level modifier for the actor.
    ///   - attributes: The attributes applied to the actor.
    ///   - genericParameters: The generic parameters associated with the actor.
    ///   - genericRequirements: The generic `where` requirements declared by the actor.
    ///   - conformances: The protocols the actor conforms to.
    ///   - members: The member declarations contained within the actor.
    static func `actor`(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ActorDeclarationBuilder members: () -> [ActorDeclarationDescriptor] = { [] },
    ) -> Self {
        .actor(ActorDescriptor(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members(),
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: ActorDescriptor) -> [T] {
        [.actor(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates an actor descriptor.
    ///
    /// - Parameters:
    ///   - identifier: The name of the actor.
    ///   - comment: An optional documentation comment for the actor.
    ///   - accessModifier: An optional access level modifier for the actor.
    ///   - attributes: The attributes applied to the actor.
    ///   - genericParameters: The generic parameters associated with the actor.
    ///   - genericRequirements: The generic `where` requirements declared by the actor.
    ///   - conformances: The protocols the actor conforms to.
    ///   - members: The member declarations contained within the actor.
    static func `actor`(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ActorDeclarationBuilder members: () -> [ActorDeclarationDescriptor] = { [] },
    ) -> Self {
        .actor(ActorDescriptor(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members(),
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: ActorDescriptor) -> [T] {
        [.actor(expression)]
    }
}

public extension TopLevelDeclarationDescriptor {
    /// Creates an actor descriptor.
    ///
    /// - Parameters:
    ///   - identifier: The name of the actor.
    ///   - comment: An optional documentation comment for the actor.
    ///   - accessModifier: An optional access level modifier for the actor.
    ///   - attributes: The attributes applied to the actor.
    ///   - genericParameters: The generic parameters associated with the actor.
    ///   - genericRequirements: The generic `where` requirements declared by the actor.
    ///   - conformances: The protocols the actor conforms to.
    ///   - members: The member declarations contained within the actor.
    static func `actor`(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ActorDeclarationBuilder members: () -> [ActorDeclarationDescriptor] = { [] },
    ) -> Self {
        .actor(ActorDescriptor(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members(),
        ))
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: ActorDescriptor) -> [T] {
        [.actor(expression)]
    }
}
