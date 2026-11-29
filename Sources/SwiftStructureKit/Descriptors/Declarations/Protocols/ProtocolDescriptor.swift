//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A descriptor representing a Swift protocol declaration.
///
/// - Note: Primary associated types are automatically added to `genericParameters`, after explicitly supplied parameters.
public struct ProtocolDescriptor: Sendable {
    /// The documentation comment attached to the protocol definition, if any.
    public let comment: DocCommentDescriptor?

    /// The access level modifier specified for the protocol, if any.
    public let accessModifier: AccessModifierDescriptor?

    /// The attributes applied to the protocol.
    public let attributes: [AttributeDescriptor]

    /// The name identifier of the protocol.
    public let identifier: String

    /// The generic type parameters declared for the protocol.
    public let genericParameters: [GenericParameterDescriptor]

    /// The generic `where` requirements declared by the protocol.
    public let genericRequirements: [TypeConstraintDescriptor]

    /// The type and protocol conformances of the protocol.
    public let conformances: [TypeReference]

    /// The member declarations contained within the protocol.
    public let members: [ProtocolMemberDescriptor]

    /// Creates a protocol descriptor using a result builder to define its members.
    ///
    /// - Parameters:
    ///   - identifier: The name of the protocol.
    ///   - comment: An optional documentation comment for the protocol.
    ///   - accessModifier: An optional access level modifier for the protocol.
    ///   - genericParameters: The generic parameters associated with the protocol.
    ///   - genericRequirements: The generic `where` requirements associated with the protocol.
    ///   - conformances: The types or protocols the protocol inherits from.
    ///   - members: A result builder closure producing the protocol's member declarations.
    init(
        _ identifier: String,
        comment: DocCommentDescriptor?,
        accessModifier: AccessModifierDescriptor?,
        attributes: [AttributeDescriptor],
        genericParameters: [GenericParameterDescriptor],
        genericRequirements: [TypeConstraintDescriptor],
        conformances: [TypeReference],
        members: [ProtocolMemberDescriptor],
    ) {
        self.comment = comment
        self.accessModifier = accessModifier
        self.attributes = attributes
        self.identifier = identifier
        // make sure primary associated types appear in the generics list
        let primaryAssociatedTypes = members.lazy.compactMap { member -> GenericParameterDescriptor? in
            if case let .associatedtype(descriptor) = member, descriptor.isPrimary {
                return GenericParameterDescriptor(descriptor.name)
            }

            return nil
        }
        self.genericParameters = genericParameters + primaryAssociatedTypes // let the renderer de-duplicate
        self.genericRequirements = genericRequirements
        self.conformances = conformances
        self.members = members
    }

    /// Creates a protocol descriptor using a result builder to define its members.
    ///
    /// Primary associated types declared by `members` are added to `genericParameters`
    /// automatically. Explicit generic types retain their order, followed by any
    /// primary associated types not already present.
    ///
    /// - Parameters:
    ///   - identifier: The name of the protocol.
    ///   - comment: An optional documentation comment for the protocol.
    ///   - accessModifier: An optional access level modifier for the protocol.
    ///   - attributes: Attributes applied to the protocol.
    ///   - genericParameters: The generic parameters associated with the protocol.
    ///   - genericRequirements: The generic `where` requirements associated with the protocol.
    ///   - conformances: The types or protocols the protocol inherits from.
    ///   - members: A result builder closure producing the protocol's member declarations.
    public init(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ProtocolMemberBuilder members: () -> [ProtocolMemberDescriptor] = { [] },
    ) {
        self.init(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members()
        )
    }
}

public extension DeclarationDescriptor {
    /// Creates a member descriptor for a protocol.
    ///
    /// - Parameters:
    ///   - identifier: The name of the protocol.
    ///   - comment: An optional documentation comment for the protocol.
    ///   - accessModifier: An optional access level modifier for the protocol.
    ///   - attributes: Attributes applied to the protocol.
    ///   - genericParameters: The generic parameters associated with the protocol.
    ///   - genericRequirements: The generic `where` requirements associated with the protocol.
    ///   - conformances: The types or protocols the protocol inherits from.
    ///   - members: A result builder closure producing the protocol's member declarations.
    static func `protocol`(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ProtocolMemberBuilder members: () -> [ProtocolMemberDescriptor] = { [] },
    ) -> Self {
        .protocol(ProtocolDescriptor(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: ProtocolDescriptor) -> [T] {
        [.protocol(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a member descriptor for a protocol.
    ///
    /// - Parameters:
    ///   - identifier: The name of the protocol.
    ///   - comment: An optional documentation comment for the protocol.
    ///   - accessModifier: An optional access level modifier for the protocol.
    ///   - attributes: Attributes applied to the protocol.
    ///   - genericParameters: The generic parameters associated with the protocol.
    ///   - genericRequirements: The generic `where` requirements associated with the protocol.
    ///   - conformances: The types or protocols the protocol inherits from.
    ///   - members: A result builder closure producing the protocol's member declarations.
    static func `protocol`(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ProtocolMemberBuilder members: () -> [ProtocolMemberDescriptor] = { [] },
    ) -> Self {
        .protocol(ProtocolDescriptor(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: ProtocolDescriptor) -> [T] {
        [.protocol(expression)]
    }
}

public extension TopLevelDeclarationDescriptor {
    /// Creates a member descriptor for a protocol.
    ///
    /// - Parameters:
    ///   - identifier: The name of the protocol.
    ///   - comment: An optional documentation comment for the protocol.
    ///   - accessModifier: An optional access level modifier for the protocol.
    ///   - attributes: Attributes applied to the protocol.
    ///   - genericParameters: The generic parameters associated with the protocol.
    ///   - genericRequirements: The generic `where` requirements associated with the protocol.
    ///   - conformances: The types or protocols the protocol inherits from.
    ///   - members: A result builder closure producing the protocol's member declarations.
    static func `protocol`(
        _ identifier: String,
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        conformances: [TypeReference] = [],
        @ProtocolMemberBuilder members: () -> [ProtocolMemberDescriptor] = { [] },
    ) -> Self {
        .protocol(ProtocolDescriptor(
            identifier,
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            conformances: conformances,
            members: members
        ))
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: ProtocolDescriptor) -> [T] {
        [.protocol(expression)]
    }
}
