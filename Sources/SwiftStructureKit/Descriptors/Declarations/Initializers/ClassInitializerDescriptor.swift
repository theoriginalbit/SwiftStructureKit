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
    let storage: _InitializerStorage

    /// Creates a class initializer signature from an initializer descriptor.
    ///
    /// - Parameter descriptor: the initializer descriptor.
    public init(_ descriptor: InitializerDescriptor) {
        self.init(copying: descriptor.storage)
    }

    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - accessModifier: An optional access modifier for the initializer.
    ///   - inheritance: Whether this initializer is `required` or an `override`.
    ///   - attributes: The attributes applied to the initializer.
    ///   - isConvenience: Whether the initializer is a `convenience` initializer.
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
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) {
        storage = _InitializerStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _RendererMutatorList {
                if let accessModifier {
                    _ClassAccessModifierMutator(accessModifier, isFinal: false)
                }
                if let inheritance {
                    _ClassInitializerInheritanceMutator(inheritance)
                }
                if isConvenience {
                    _ConvenienceModifierMutator()
                }
            },
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effectsMutator: _FunctionEffectsMutator(effects),
            body: CodeBlockDescriptor(body)
        )
    }

    init(copying descriptor: _InitializerStorage) {
        self.storage = descriptor
    }
}

extension ClassInitializerDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: ClassInitializerDescriptor) -> [T] {
        [.initializer(expression)]
    }

    static func buildExpression(_ expression: InitializerDescriptor) -> [T] {
        [.initializer(ClassInitializerDescriptor(copying: expression.storage))]
    }
}
