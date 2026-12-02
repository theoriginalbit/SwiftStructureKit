//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function descriptor.
public struct ClassFunctionDescriptor: Sendable {
    /// A comment to document the function.
    public let comment: DocCommentDescriptor?

    /// The attributes applied to the function.
    public let attributes: [AttributeDescriptor]

    /// An access modifier.
    public let accessModifier: ClassAccessModifierDescriptor?

    /// Whether the  function should have the `final` keyword attached.
    public let isFinal: Bool

    /// Whether this function is overriding a function from a parent class.
    public let isOverride: Bool

    /// Whether the function is statically accessible.
    public let staticModifier: ClassFunctionStaticModifier?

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

    /// The body definition of the function.
    public let body: CodeBlockDescriptor

    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isFinal: Whether the  function should have the `final` keyword attached.
    ///   - isOverride: Whether this function requires the `override` keyword.
    ///   - staticModifier: Whether the function is `static` or `class` accessible.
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
        accessModifier: ClassAccessModifierDescriptor? = nil,
        isFinal: Bool = false,
        isOverride: Bool = false,
        staticModifier: ClassFunctionStaticModifier? = nil,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
        body: CodeBlockDescriptor = [],
    ) {
        self.comment = comment
        self.accessModifier = accessModifier
        self.isFinal = isFinal
        self.isOverride = isOverride
        self.staticModifier = staticModifier
        self.attributes = attributes
        self.name = name
        self.parameters = parameters
        self.genericParameters = genericParameters
        self.genericRequirements = genericRequirements
        self.effects = effects
        self.returns = returns
        self.body = body
    }

    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isFinal: Whether the  function should have the `final` keyword attached.
    ///   - isOverride: Whether this function requires the `override` keyword.
    ///   - staticModifier: Whether the function is `static` or `class` accessible.
    ///   - name: The identifier of the function.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - returns: A ``TypeReference`` describing the function's return type.
    ///   - body: The statements in the function body.
    @_disfavoredOverload public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isFinal: Bool = false,
        isOverride: Bool = false,
        staticModifier: ClassFunctionStaticModifier? = nil,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
        body: CodeBlockDescriptor = [],
    ) {
        self.init(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier.map(ClassAccessModifierDescriptor.init(from:)),
            isFinal: isFinal,
            isOverride: isOverride,
            staticModifier: staticModifier,
            name: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
            body: body,
        )
    }

    init(from descriptor: FunctionDescriptor) {
        self.init(
            comment: descriptor.signature.comment,
            attributes: descriptor.signature.attributes,
            accessModifier: descriptor.signature.accessModifier.map(ClassAccessModifierDescriptor.init(from:)),
            isFinal: false,
            isOverride: false,
            staticModifier: nil,
            name: descriptor.signature.name,
            parameters: descriptor.signature.parameters,
            genericParameters: descriptor.signature.genericParameters,
            genericRequirements: descriptor.signature.genericRequirements,
            effects: descriptor.signature.effects,
            returns: descriptor.signature.returns,
            body: descriptor.body,
        )
    }
}

public extension ClassFunctionDescriptor {
    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isFinal: Whether the  function should have the `final` keyword attached.
    ///   - isOverride: Whether this function requires the `override` keyword.
    ///   - staticModifier: Whether the function is `static` or `class` accessible.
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
        accessModifier: ClassAccessModifierDescriptor? = nil,
        isFinal: Bool = false,
        isOverride: Bool = false,
        staticModifier: ClassFunctionStaticModifier? = nil,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            isFinal: isFinal,
            isOverride: isOverride,
            staticModifier: staticModifier,
            name: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
            body: CodeBlockDescriptor(body)
        )
    }

    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isFinal: Whether the  function should have the `final` keyword attached.
    ///   - isOverride: Whether this function requires the `override` keyword.
    ///   - staticModifier: Whether the function is `static` or `class` accessible.
    ///   - name: The identifier of the function.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    ///   - returns: A ``TypeReference`` describing the function's return type.
    ///   - body: The statements in the function body.
    @_disfavoredOverload init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isFinal: Bool = false,
        isOverride: Bool = false,
        staticModifier: ClassFunctionStaticModifier? = nil,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier.map(ClassAccessModifierDescriptor.init(from:)),
            isFinal: isFinal,
            isOverride: isOverride,
            staticModifier: staticModifier,
            name: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            returns: returns,
            body: CodeBlockDescriptor(body),
        )
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a member descriptor for a function.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - accessModifier: An optional access modifier (e.g. `public`, `private`) for the function.
    ///   - isFinal: Whether the  function should have the `final` keyword attached.
    ///   - isOverride: Whether this function requires the `override` keyword.
    ///   - staticModifier: Whether the function is `static` or `class` accessible.
    ///   - attributes: Attributes applied to the function.
    ///   - name: The name of the function.
    ///   - returns: An optional ``TypeReference`` describing the function's return type. Defaults to `nil` (no return value).
    ///   - parameters: The list of parameters the function accepts. Defaults to an empty list.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: Effect specifiers (e.g. `throws`, `async`) for the function.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the function's body.
    /// - Returns: A `.function` member descriptor configured as a named function.
    static func function(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: ClassAccessModifierDescriptor? = nil,
        isFinal: Bool = false,
        isOverride: Bool = false,
        staticModifier: ClassFunctionStaticModifier? = nil,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.function(ClassFunctionDescriptor(
            comment: comment,
            attributes: attributes,
            accessModifier: accessModifier,
            isFinal: isFinal,
            isOverride: isOverride,
            staticModifier: staticModifier,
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
    static func buildExpression(_ expression: ClassFunctionDescriptor) -> [T] {
        [.function(expression)]
    }

    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(ClassFunctionDescriptor(from: expression))]
    }
}
