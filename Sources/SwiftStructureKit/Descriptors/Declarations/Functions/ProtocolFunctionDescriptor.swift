//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function signature.
public struct ProtocolFunctionDescriptor: Sendable {
    let storage: _FunctionStorage

    /// Creates a function signature from a function descriptor.
    ///
    /// Use this initializer to have a protocol function requirement to specify actor
    /// requirements such as nonisolated.
    ///
    /// - Parameter descriptor: the function descriptor.
    public init(_ descriptor: ActorFunctionDescriptor) {
        self.init(copying: descriptor.storage)
    }

    /// Creates a function signature from a function descriptor.
    ///
    /// - Parameter descriptor: the function descriptor.
    public init(_ descriptor: ClassFunctionDescriptor) {
        self.init(copying: descriptor.storage)
    }

    /// Creates a function signature from a function descriptor.
    ///
    /// - Parameter descriptor: the function descriptor.
    public init(_ descriptor: FunctionDescriptor) {
        self.init(copying: descriptor.storage)
    }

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
        storage = _FunctionStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _FunctionDescriptorMutatorsList {
                _AccessModifierMutator(accessModifier)
                if isStatic {
                    _StaticKeywordMutator()
                }
            },
            identifier: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effectsMutator: .mutate(with: effects),
            returns: returns,
            body: nil
        )
    }

    init(copying storage: _FunctionStorage) {
        self.storage = _FunctionStorage(
            comment: storage.comment,
            attributes: storage.attributes,
            modifiersMutator: storage.modifiersMutator?.stripProtocolInvalidModifiers(),
            identifier: storage.identifier,
            parameters: storage.parameters,
            genericParameters: storage.genericParameters,
            genericRequirements: storage.genericRequirements,
            effectsMutator: storage.effectsMutator,
            returns: storage.returns,
            body: nil
        )
    }
}

extension ProtocolFunctionDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<ProtocolMemberDescriptor> {
    static func buildExpression(_ expression: ProtocolFunctionDescriptor) -> Result {
        [.function(expression)]
    }

    static func buildExpression(_ expression: ActorFunctionDescriptor) -> Result {
        [.function(ProtocolFunctionDescriptor(copying: expression.storage))]
    }

    static func buildExpression(_ expression: ClassFunctionDescriptor) -> Result {
        [.function(ProtocolFunctionDescriptor(copying: expression.storage))]
    }

    static func buildExpression(_ expression: FunctionDescriptor) -> Result {
        [.function(ProtocolFunctionDescriptor(copying: expression.storage))]
    }
}
