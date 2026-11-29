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
    public init(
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
    ///   - accessModifier: An optional access modifier for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - kind: Whether the declaration is an initializer, named function, or subscript.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - body: The statements in the function body.
    public init(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        kind: FunctionSignatureDescriptor.Kind,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            signature: .init(
                comment: comment,
                accessModifier: accessModifier,
                attributes: attributes,
                kind: kind,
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
    /// - Returns: A `.function` member descriptor configured as an initializer.
    static func initializer(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: Bool = false,
        convenience: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        FunctionDescriptor(
            signature: .init(
                comment: comment,
                accessModifier: accessModifier,
                attributes: attributes,
                kind: .initializer(
                    failable: failable,
                    convenience: convenience
                ),
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
            ),
            body: body,
        )
    }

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
        FunctionDescriptor(
            signature: .init(
                comment: comment,
                accessModifier: accessModifier,
                attributes: attributes,
                kind: .function(
                    name,
                    returns: returns,
                    isStatic: isStatic
                ),
                parameters: parameters,
                genericParameters: genericParameters,
                genericRequirements: genericRequirements,
                effects: effects,
            ),
            body: body,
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
    /// - Returns: A `.function` member descriptor configured as an initializer.
    static func initializer(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.function(FunctionDescriptor.initializer(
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
        Self.function(FunctionDescriptor.function(
            comment: comment,
            accessModifier: accessModifier,
            attributes: attributes,
            name: name,
            returns: returns,
            isStatic: isStatic,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: body,
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(expression)]
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.member(.function(expression))]
    }
}
