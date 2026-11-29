//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A subscript function.
public struct SubscriptDescriptor: Sendable {
    /// The signature of the subscript function.
    public let signature: SubscriptSignatureDescriptor

    /// The body definition of the subscript function.
    public let body: CodeBlockDescriptor

    /// A subscript function descriptor.
    ///
    /// - Parameters:
    ///   - signature: The subscript function signature.
    ///   - body: The statements in the subscript function body.
    public init(signature: SubscriptSignatureDescriptor, body: CodeBlockDescriptor) {
        self.signature = signature
        self.body = body
    }

    /// Creates a subscript function.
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
    ///   - body: The statements in the subscript function body.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference = .void,
        body: CodeBlockDescriptor = [],
    ) {
        self.init(
            signature: SubscriptSignatureDescriptor(
                comment: comment,
                attributes: attributes,
                accessModifier: accessModifier,
                isStatic: isStatic,
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
                returns: returns
            ),
            body: body,
        )
    }
}

public extension SubscriptDescriptor {
    /// A subscript function descriptor.
    ///
    /// - Parameters:
    ///   - signature: The subscript function signature.
    ///   - body: The statements in the subscript function body.
    init(
        signature: SubscriptSignatureDescriptor,
        @CodeBlockBuilder body: () -> [StatementDescriptor]
    ) {
        self.init(signature: signature, body: CodeBlockDescriptor(body))
    }

    /// Creates a subscript function.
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
    ///   - body: The statements in the subscript function body.
    init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference = .void,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            signature: SubscriptSignatureDescriptor(
                comment: comment,
                attributes: attributes,
                accessModifier: accessModifier,
                isStatic: isStatic,
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
                returns: returns
            ),
            body: body,
        )
    }
}

public extension DeclarationDescriptor {
    /// Creates member descriptor for a subscript function.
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
    ///   - body: The statements in the subscript function body.
    static func `subscript`(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference = .void,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) -> Self {
        Self.subscript(SubscriptDescriptor(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            isStatic: isStatic,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
            body: body,
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: SubscriptDescriptor) -> [T] {
        [.subscript(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates member descriptor for a subscript function.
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
    ///   - body: The statements in the subscript function body.
    static func `subscript`(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference = .void,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) -> Self {
        Self.subscript(SubscriptDescriptor(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            isStatic: isStatic,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
            body: body,
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: SubscriptDescriptor) -> [T] {
        [.subscript(expression)]
    }
}
