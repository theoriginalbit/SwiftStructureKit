//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A function descriptor.
public struct ClassFunctionDescriptor: Sendable {
    let storage: _FunctionStorage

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
        staticModifier: ClassStaticModifier? = nil,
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
            modifiersMutator: _FunctionDescriptorMutatorsList {
                if let accessModifier {
                    _ClassAccessModifierMutator(accessModifier, isFinal: isFinal)
                }
                if isFinal {
                    _FinalKeywordMutator()
                }
                if isOverride {
                    _OverrideKeywordMutator()
                }
                if let staticModifier {
                    _ClassStaticModifierKeywordMutator(staticModifier)
                }
            },
            identifier: name,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effectsMutator: .mutate(with: effects),
            returns: returns,
            body: CodeBlockDescriptor(body)
        )
    }

    init(copying descriptor: _FunctionStorage) {
        self.storage = descriptor
    }
}

extension ClassFunctionDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: ClassFunctionDescriptor) -> Result {
        [.function(expression)]
    }

    static func buildExpression(_ expression: FunctionDescriptor) -> Result {
        [.function(ClassFunctionDescriptor(copying: expression.storage))]
    }
}
