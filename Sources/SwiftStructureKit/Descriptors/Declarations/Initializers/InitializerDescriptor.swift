//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An initializer.
public struct InitializerDescriptor: Sendable {
    /// The signature of the initializer.
    public let signature: InitializerSignatureDescriptor

    /// The body definition of the initializer.
    public let body: CodeBlockDescriptor

    /// An initializer descriptor.
    ///
    /// - Parameters:
    ///   - signature: The initializer signature.
    ///   - body: The statements in the initializer body.
    public init(signature: InitializerSignatureDescriptor, body: CodeBlockDescriptor) {
        self.signature = signature
        self.body = body
    }

    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - accessModifier: An optional access modifier for the initializer.
    ///   - attributes: The attributes applied to the initializer.
    ///   - failable: Whether the initializer should be declared as `init`, `init?`, or `init!`.
    ///   - parameters: The parameters accepted by the initializer.
    ///   - genericParameters: The generic parameters declared by the initializer.
    ///   - genericRequirements: The generic `where` requirements declared by the initializer.
    ///   - effects: The initializer's `async` and throwing specifiers.
    ///   - body: The statements in the initializer body.
    public init(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: InitializerSignatureDescriptor.FailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        body: CodeBlockDescriptor = [],
    ) {
        self.init(
            signature: InitializerSignatureDescriptor(
                comment: comment,
                accessModifier: accessModifier,
                attributes: attributes,
                failable: failable,
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
            ),
            body: body,
        )
    }
}

public extension InitializerDescriptor {
    /// An initializer descriptor.
    ///
    /// - Parameters:
    ///   - signature: The initializer signature.
    ///   - body: The statements in the initializer body.
    init(
        signature: InitializerSignatureDescriptor,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(signature: signature, body: CodeBlockDescriptor(body))
    }

    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - accessModifier: An optional access modifier for the initializer.
    ///   - attributes: The attributes applied to the initializer.
    ///   - failable: Whether the initializer should be declared as `init`, `init?`, or `init!`.
    ///   - parameters: The parameters accepted by the initializer.
    ///   - genericParameters: The generic parameters declared by the initializer.
    ///   - genericRequirements: The generic `where` requirements declared by the initializer.
    ///   - effects: The initializer's `async` and throwing specifiers.
    ///   - body: The statements in the initializer body.
    init(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: InitializerSignatureDescriptor.FailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            signature: InitializerSignatureDescriptor(
                comment: comment,
                accessModifier: accessModifier,
                attributes: attributes,
                failable: failable,
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
            ),
            body: CodeBlockDescriptor(body),
        )
    }
}

public extension DeclarationDescriptor {
    /// Creates a member descriptor for an initializer.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - accessModifier: An optional access modifier (e.g. `public`, `private`) for the initializer.
    ///   - attributes: Attributes applied to the initializer.
    ///   - failable: Whether the initializer is failable (i.e. `init?`).
    ///   - parameters: The list of parameters the initializer accepts. Defaults to an empty list.
    ///   - genericParameters: The generic parameters declared by the initializer.
    ///   - genericRequirements: The generic `where` requirements declared by the initializer.
    ///   - effects: Effect specifiers (e.g. `throws`, `async`) for the initializer.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the initializer's body.
    /// - Returns: A ``DeclarationDescriptor/initializer(_:)`` member descriptor configured as an initializer.
    static func initializer(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: InitializerSignatureDescriptor.FailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.initializer(InitializerDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: body,
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: InitializerDescriptor) -> [T] {
        [.initializer(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a member descriptor for an initializer.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - accessModifier: An optional access modifier (e.g. `public`, `private`) for the initializer.
    ///   - attributes: Attributes applied to the initializer.
    ///   - failable: Whether the initializer is failable (i.e. `init?`).
    ///   - parameters: The list of parameters the initializer accepts. Defaults to an empty list.
    ///   - genericParameters: The generic parameters declared by the initializer.
    ///   - genericRequirements: The generic `where` requirements declared by the initializer.
    ///   - effects: Effect specifiers (e.g. `throws`, `async`) for the initializer.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the initializer's body.
    /// - Returns: A ``DeclarationDescriptor/initializer(_:)`` member descriptor configured as an initializer.
    static func initializer(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: InitializerSignatureDescriptor.FailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.initializer(InitializerDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: body,
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: InitializerDescriptor) -> [T] {
        [.initializer(expression)]
    }
}
