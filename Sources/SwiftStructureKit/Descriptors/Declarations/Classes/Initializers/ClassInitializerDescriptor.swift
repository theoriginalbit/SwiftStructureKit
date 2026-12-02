//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// The inheritance modifier for a class initializer.
public enum ClassInitializerInheritanceDescriptor: Sendable {
    /// Marks the initializer as required by subclasses.
    case required

    /// Marks the initializer as an override of a superclass initializer.
    case override
}

/// An initializer.
public struct ClassInitializerDescriptor: Sendable {
    /// A comment to document the function.
    public let comment: DocCommentDescriptor?

    /// The attributes applied to the function.
    public let attributes: [AttributeDescriptor]

    /// An access modifier.
    public let accessModifier: ClassAccessModifierDescriptor?

    /// Whether this initializer is `required` or an `override`.
    public let inheritance: ClassInitializerInheritanceDescriptor?

    /// Whether the initializer is a `convenience` initializer.
    public let isConvenience: Bool

    /// Whether the initializer should be declared as `init`, `init?`, or `init!`.
    public let failable: InitializerFailableDescriptor?

    /// The function parameters that would be accepted as arguments.
    public let parameters: ParametersList

    /// The generic parameters declared by the function.
    public let genericParameters: [GenericParameterDescriptor]

    /// The generic `where` requirements declared by the function.
    public let genericRequirements: [TypeConstraintDescriptor]

    /// The effect specifiers of the function, such as `async` and `throws`.
    public let effects: EffectSpecifiers<FunctionThrowingSpecifier>

    /// The body definition of the initializer.
    public let body: CodeBlockDescriptor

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
        accessModifier: ClassAccessModifierDescriptor? = nil,
        inheritance: ClassInitializerInheritanceDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isConvenience: Bool = false,
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        body: CodeBlockDescriptor = [],
    ) {
        self.comment = comment
        self.accessModifier = accessModifier
        self.inheritance = inheritance
        self.attributes = attributes
        self.isConvenience = isConvenience
        self.failable = failable
        self.parameters = parameters
        self.genericParameters = genericParameters
        self.genericRequirements = genericRequirements
        self.effects = effects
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
    @_disfavoredOverload public init(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        inheritance: ClassInitializerInheritanceDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isConvenience: Bool = false,
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        body: CodeBlockDescriptor = [],
    ) {
        self.init(
            comment: comment,
            accessModifier: accessModifier.map(ClassAccessModifierDescriptor.init(from:)),
            inheritance: inheritance,
            attributes: attributes,
            isConvenience: isConvenience,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: body
        )
    }

    init(from descriptor: InitializerDescriptor) {
        self.init(
            comment: descriptor.signature.comment,
            accessModifier: descriptor.signature.accessModifier.map(ClassAccessModifierDescriptor.init(from:)),
            inheritance: nil,
            attributes: descriptor.signature.attributes,
            isConvenience: false,
            failable: descriptor.signature.failable,
            parameters: descriptor.signature.parameters,
            genericParameters: descriptor.signature.genericParameters,
            genericRequirements: descriptor.signature.genericRequirements,
            effects: descriptor.signature.effects,
            body: descriptor.body
        )
    }
}

public extension ClassInitializerDescriptor {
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
        accessModifier: ClassAccessModifierDescriptor? = nil,
        inheritance: ClassInitializerInheritanceDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isConvenience: Bool = false,
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            comment: comment,
            accessModifier: accessModifier,
            inheritance: inheritance,
            attributes: attributes,
            isConvenience: isConvenience,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: CodeBlockDescriptor(body)
        )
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
    @_disfavoredOverload init(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        inheritance: ClassInitializerInheritanceDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isConvenience: Bool = false,
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(
            comment: comment,
            accessModifier: accessModifier.map(ClassAccessModifierDescriptor.init(from:)),
            inheritance: inheritance,
            attributes: attributes,
            isConvenience: isConvenience,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: CodeBlockDescriptor(body)
        )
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
        accessModifier: ClassAccessModifierDescriptor? = nil,
        inheritance: ClassInitializerInheritanceDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isConvenience: Bool = false,
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.initializer(ClassInitializerDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            inheritance: inheritance,
            attributes: attributes,
            isConvenience: isConvenience,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effects: effects,
            body: body,
        ))
    }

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
    @_disfavoredOverload static func initializer(
        comment: DocCommentDescriptor? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        inheritance: ClassInitializerInheritanceDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isConvenience: Bool = false,
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) -> Self {
        Self.initializer(ClassInitializerDescriptor(
            comment: comment,
            accessModifier: accessModifier,
            inheritance: inheritance,
            attributes: attributes,
            isConvenience: isConvenience,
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
    static func buildExpression(_ expression: ClassInitializerDescriptor) -> [T] {
        [.initializer(expression)]
    }

    static func buildExpression(_ expression: InitializerDescriptor) -> [T] {
        [.initializer(ClassInitializerDescriptor(from: expression))]
    }
}
