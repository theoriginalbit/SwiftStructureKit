//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function.
public struct FunctionDescriptor: Sendable {
    /// The signature of the function.
    public let signature: FunctionSignatureDescriptor

    /// The body definition of the function.
    public let body: CodeBlockDescriptor

    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - signature: The function signature.
    ///   - body: The statements in the function body.
    public init(signature: FunctionSignatureDescriptor, body: CodeBlockDescriptor) {
        self.signature = signature
        self.body = body
    }

    /// A function descriptor.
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
    ///   - body: The statements in the function body.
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
        body: CodeBlockDescriptor = [],
    ) {
        self.init(
            signature: .init(
                comment: comment,
                attributes: attributes,
                accessModifier: accessModifier,
                isStatic: isStatic,
                name: name,
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
            ),
            body: body,
        )
    }
}

public extension FunctionDescriptor {
    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - signature: The function signature.
    ///   - body: The statements in the function body.
    init(
        signature: FunctionSignatureDescriptor,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.signature = signature
        self.body = CodeBlockDescriptor(body)
    }

    /// A function descriptor.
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
    ///   - body: The statements in the function body.
    init(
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
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            signature: .init(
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
            ),
            body: CodeBlockDescriptor(body),
        )
    }
}

public extension DeclarationDescriptor {
    /// Creates a member descriptor for a function.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - accessModifier: An optional access modifier (e.g. `public`, `private`) for the function.
    ///   - attributes: Attributes applied to the function.
    ///   - name: The name of the function.
    ///   - returns: An optional ``TypeReference`` describing the function's return type. Defaults to `nil` (no return value).
    ///   - isStatic: Whether the function is a static member. Defaults to `false`.
    ///   - parameters: The list of parameters the function accepts. Defaults to an empty list.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: Effect specifiers (e.g. `throws`, `async`) for the function.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the function's body.
    /// - Returns: A `.function` member descriptor configured as a named function.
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
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.function(FunctionDescriptor(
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
            body: body,
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a member descriptor for a function.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - accessModifier: An optional access modifier (e.g. `public`, `private`) for the function.
    ///   - attributes: Attributes applied to the function.
    ///   - name: The name of the function.
    ///   - returns: An optional ``TypeReference`` describing the function's return type. Defaults to `nil` (no return value).
    ///   - isStatic: Whether the function is a static member. Defaults to `false`.
    ///   - parameters: The list of parameters the function accepts. Defaults to an empty list.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: Effect specifiers (e.g. `throws`, `async`) for the function.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the function's body.
    /// - Returns: A `.function` member descriptor configured as a named function.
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
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.function(FunctionDescriptor(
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
            body: body,
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(expression)]
    }
}

public extension TopLevelDeclarationDescriptor {
    /// Creates a member descriptor for a function.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - accessModifier: An optional access modifier (e.g. `public`, `private`) for the function.
    ///   - attributes: Attributes applied to the function.
    ///   - name: The name of the function.
    ///   - returns: An optional ``TypeReference`` describing the function's return type. Defaults to `nil` (no return value).
    ///   - isStatic: Whether the function is a static member. Defaults to `false`.
    ///   - parameters: The list of parameters the function accepts. Defaults to an empty list.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: Effect specifiers (e.g. `throws`, `async`) for the function.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the function's body.
    /// - Returns: A `.function` member descriptor configured as a named function.
    static func function(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        name: String,
        returns: TypeReference? = nil,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.function(FunctionDescriptor(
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
            body: body,
        ))
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(expression)]
    }
}
