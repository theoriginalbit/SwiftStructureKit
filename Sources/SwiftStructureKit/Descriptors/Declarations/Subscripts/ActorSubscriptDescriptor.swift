//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A subscript descriptor.
public struct ActorSubscriptDescriptor: Sendable {
    let storage: _SubscriptStorage

    /// Creates a subscript function.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isNonisolated: Whether the function is nonisolated.
    ///   - isStatic: Whether the subscript is statically accessible.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    ///   - effects: The `get` body's `async` and throwing specifiers.
    ///   - getter: The statements in the subscript function body.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isNonisolated: Bool = false,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        returns: TypeReference = .void,
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        @CodeBlockBuilder getter: () -> [StatementDescriptor] = { [] },
    ) {
        storage = _SubscriptStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _FunctionDescriptorMutatorsList {
                if let accessModifier {
                    _AccessModifierMutator(accessModifier)
                }
                if isNonisolated {
                    _NonisolatedKeywordMutator()
                }
                if isStatic {
                    _StaticKeywordMutator()
                }
            },
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            returns: returns,
            kind: .implementation(
                getter: CodeBlockDescriptor(getter),
                .effects(effects),
            )
        )
    }

    /// Creates a subscript function.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isNonisolated: Whether the function is nonisolated.
    ///   - isStatic: Whether the subscript is statically accessible.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    ///   - getter: The statements in the subscript `get` body.
    ///   - setter: The statements in the subscript `set` body.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
        isNonisolated: Bool = false,
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        returns: TypeReference = .void,
        @CodeBlockBuilder getter: () -> [StatementDescriptor],
        @CodeBlockBuilder setter: () -> [StatementDescriptor],
    ) {
        storage = _SubscriptStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _FunctionDescriptorMutatorsList {
                if let accessModifier {
                    _AccessModifierMutator(accessModifier)
                }
                if isNonisolated {
                    _NonisolatedKeywordMutator()
                }
                if isStatic {
                    _StaticKeywordMutator()
                }
            },
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            returns: returns,
            kind: .implementation(
                getter: CodeBlockDescriptor(getter),
                .setter(CodeBlockDescriptor(setter)),
            )
        )
    }

    init(copying descriptor: _SubscriptStorage) {
        self.storage = descriptor
    }
}

extension ActorSubscriptDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<ActorDeclarationDescriptor> {
    static func buildExpression(_ expression: ActorSubscriptDescriptor) -> Result {
        [.subscript(expression)]
    }

    static func buildExpression(_ expression: SubscriptDescriptor) -> Result {
        [.subscript(ActorSubscriptDescriptor(copying: expression.storage))]
    }
}
