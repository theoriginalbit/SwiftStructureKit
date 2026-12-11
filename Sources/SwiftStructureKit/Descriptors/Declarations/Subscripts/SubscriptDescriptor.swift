//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A subscript descriptor.
public struct SubscriptDescriptor: Sendable {
    let storage: _SubscriptStorage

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
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    ///   - effects: The `get` body's `async` and throwing specifiers.
    ///   - getter: The statements in the subscript function body.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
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
}

extension SubscriptDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: SubscriptDescriptor) -> [T] {
        [.subscript(expression)]
    }
}
