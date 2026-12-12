//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An initializer signature.
public struct ProtocolInitializerDescriptor: Sendable {
    let storage: _InitializerStorage

    /// Creates an initializer signature from an initializer descriptor.
    ///
    /// - Parameter descriptor: the initializer descriptor.
    public init(_ descriptor: InitializerDescriptor) {
        self.init(copying: descriptor.storage)
    }

    /// Creates an initializer signature from an initializer descriptor.
    ///
    /// - Parameter descriptor: the initializer descriptor.
    public init(_ descriptor: ClassInitializerDescriptor) {
        self.init(copying: descriptor.storage)
    }

    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - failable: Whether the initializer should be declared as `init`, `init?`, or `init!`.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - effects: The function's `async` and throwing specifiers.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        failable: InitializerFailableDescriptor? = nil,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
    ) {
        storage = _InitializerStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: nil,
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effectsMutator: _FunctionEffectsMutator(effects),
            body: nil
        )
    }

    init(copying storage: _InitializerStorage) {
        self.storage = _InitializerStorage(
            comment: storage.comment,
            attributes: storage.attributes,
            modifiersMutator: storage.modifiersMutator?.stripProtocolInvalidModifiers(),
            failable: storage.failable,
            parameters: storage.parameters,
            genericParameters: storage.genericParameters,
            genericRequirements: storage.genericRequirements,
            effectsMutator: storage.effectsMutator,
            body: nil
        )
    }
}

extension ProtocolInitializerDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: ProtocolInitializerDescriptor) -> Result {
        [.initializer(expression)]
    }

    public static func buildExpression(_ expression: ClassInitializerDescriptor) -> Result {
        [.initializer(ProtocolInitializerDescriptor(copying: expression.storage))]
    }

    public static func buildExpression(_ expression: InitializerDescriptor) -> Result {
        [.initializer(ProtocolInitializerDescriptor(copying: expression.storage))]
    }
}
