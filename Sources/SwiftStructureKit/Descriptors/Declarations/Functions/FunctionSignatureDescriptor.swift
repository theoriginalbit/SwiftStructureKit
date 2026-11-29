//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function signature.
public struct FunctionSignatureDescriptor: Sendable {
    /// A comment to document the function.
    public let comment: DocCommentDescriptor?

    /// The attributes applied to the function.
    public let attributes: [AttributeDescriptor]

    /// An access modifier.
    public let accessModifier: AccessModifierDescriptor?

    /// Whether the function is statically accessible.
    public let isStatic: Bool

    /// The identifier of the function.
    public let name: String

    /// The function parameters that would be accepted as arguments.
    public let parameters: ParametersList

    /// The generic parameters declared by the function.
    public let genericParameters: [GenericParameterDescriptor]

    /// The generic `where` requirements declared by the function.
    public let genericRequirements: [TypeConstraintDescriptor]

    /// The effect specifiers of the function, such as `async` and `throws`.
    public let effects: EffectSpecifiers<FunctionThrowingSpecifier>

    /// A ``TypeReference`` describing the function's return type.
    public let returns: TypeReference?

    /// Creates a function signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isStatic: Whether the function is statically accessible.
    ///   - name: The identifier of the function.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - returns: A ``TypeReference`` describing the function's return type.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
    ) {
        self.comment = comment
        self.accessModifier = accessModifier
        self.isStatic = isStatic
        self.attributes = attributes
        self.name = name
        self.parameters = parameters
        self.genericParameters = genericParameters
        self.genericRequirements = genericRequirements
        self.effects = effects
        self.returns = returns
    }
}

public extension ProtocolMemberDescriptor {
    /// Creates a function signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isStatic: Whether the function is statically accessible.
    ///   - name: The identifier of the function.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - returns: A ``TypeReference`` describing the function's return type.
    static func function(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
    ) -> Self {
        Self.function(FunctionSignatureDescriptor(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            isStatic: isStatic,
            name: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
        ))
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: FunctionSignatureDescriptor) -> Result {
        [.function(expression)]
    }
}
