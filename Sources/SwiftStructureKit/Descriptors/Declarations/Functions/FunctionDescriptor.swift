//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function.
public struct FunctionDescriptor: Sendable {
    let storage: _FunctionStorage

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
            body: nil,
        )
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
        @CodeBlockBuilder body: () -> [StatementDescriptor],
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
            body: CodeBlockDescriptor(body),
        )
    }

    init(copying descriptor: _FunctionStorage) {
        self.storage = descriptor
    }
}

extension FunctionDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(expression)]
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: FunctionDescriptor) -> [T] {
        [.function(expression)]
    }
}
