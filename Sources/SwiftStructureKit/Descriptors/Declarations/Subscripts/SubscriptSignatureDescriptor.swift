//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A subscript function signature.
public struct SubscriptSignatureDescriptor: Sendable {
    /// A comment to document the function.
    public let comment: DocCommentDescriptor?

    /// The attributes applied to the function.
    public let attributes: [AttributeDescriptor]

    /// An access modifier.
    public let accessModifier: AccessModifierDescriptor?

    /// Whether the subscript is statically accessible.
    public let isStatic: Bool

    /// The function parameters that would be accepted as arguments.
    public let parameters: ParametersList

    /// The generic parameters declared by the function.
    public let genericParameters: [GenericParameterDescriptor]

    /// The generic `where` requirements declared by the function.
    public let genericRequirements: [TypeConstraintDescriptor]

    /// The effect specifiers of the function, such as `async` and `throws`.
    public let effects: EffectSpecifiers<FunctionThrowingSpecifier>

    /// A ``TypeReference`` describing the subscripts's return type.
    public let returns: TypeReference
    
    /// Creates a subscript function signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isStatic: Whether the subscript is statically accessible.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference
    ) {
        self.comment = comment
        self.attributes = attributes
        self.accessModifier = accessModifier
        self.isStatic = isStatic
        self.parameters = parameters
        self.genericParameters = genericParameters
        self.genericRequirements = genericRequirements
        self.effects = effects
        self.returns = returns
    }
}

public extension ProtocolMemberDescriptor {
    /// Creates a subscript function signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isStatic: Whether the subscript is statically accessible.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    static func `subscript`(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference,
    ) -> Self {
        Self.subscript(SubscriptSignatureDescriptor(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            isStatic: isStatic,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
        ))
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: SubscriptSignatureDescriptor) -> Result {
        [.subscript(expression)]
    }
}
