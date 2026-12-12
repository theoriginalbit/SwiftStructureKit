//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function descriptor.
public struct ActorFunctionDescriptor: Sendable {
    let storage: _FunctionStorage

    /// A function descriptor.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - accessModifier: An optional access modifier for the function.
    ///   - isNonisolated: Whether the function is nonisolated.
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
        isNonisolated: Bool = false,
        isStatic: Bool = false,
        name: String,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        effects: EffectSpecifiers<FunctionThrowingSpecifier> = .none,
        returns: TypeReference? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor] = { [] },
    ) {
        storage = _FunctionStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _RendererMutatorList {
                if let accessModifier {
                    _AccessModifierMutator(accessModifier)
                }
                if isNonisolated {
                    _NonisolatedModifierMutator()
                }
                if isStatic {
                    _StaticModifierMutator()
                }
            },
            identifier: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effectsMutator: _FunctionEffectsMutator(effects),
            returns: returns,
            body: CodeBlockDescriptor(body),
        )
    }

    init(copying descriptor: _FunctionStorage) {
        self.storage = descriptor
    }
}

extension ActorFunctionDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<ActorDeclarationDescriptor> {
    static func buildExpression(_ expression: ActorFunctionDescriptor) -> Result {
        [.function(expression)]
    }

    static func buildExpression(_ expression: FunctionDescriptor) -> Result {
        [.function(ActorFunctionDescriptor(copying: expression.storage))]
    }
}
