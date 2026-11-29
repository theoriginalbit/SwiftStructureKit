//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An initializer signature.
public struct InitializerSignatureDescriptor: Sendable {
    public enum FailableDescriptor: Sendable {
        /// Whether the initializer should be declared as `init?`.
        case optional

        /// Whether the initializer should be declared as `init!`.
        case forced
    }

    /// A comment to document the function.
    public let comment: DocCommentDescriptor?

    /// An access modifier.
    public let accessModifier: AccessModifierDescriptor?

    /// The attributes applied to the function.
    public let attributes: [AttributeDescriptor]

    /// Whether the initializer should be declared as `init`, `init?`, or `init!`.
    public let failable: FailableDescriptor?

    /// The function parameters that would be accepted as arguments.
    public let parameters: ParametersList

    /// The generic parameters declared by the function.
    public let genericParameters: [GenericParameterDescriptor]

    /// The generic `where` requirements declared by the function.
    public let genericRequirements: [TypeConstraintDescriptor]

    /// The effect specifiers of the function, such as `async` and `throws`.
    public let effects: EffectSpecifiers<FunctionThrowingSpecifier>

    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - failable: Whether the initializer should be declared as `init`, `init?`, or `init!`.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    public init(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: FailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
    ) {
        self.comment = comment
        self.accessModifier = accessModifier
        self.attributes = attributes
        self.failable = failable
        self.parameters = parameters
        self.genericParameters = genericParameters
        self.genericRequirements = genericRequirements
        self.effects = effects
    }
}

public extension ProtocolMemberDescriptor {
    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - failable: Whether the initializer should be declared as `init`, `init?`, or `init!`.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    static func initializer(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: InitializerSignatureDescriptor.FailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
    ) -> Self {
        Self.initializer(InitializerSignatureDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
        ))
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: InitializerSignatureDescriptor) -> Result {
        [.initializer(expression)]
    }
}
