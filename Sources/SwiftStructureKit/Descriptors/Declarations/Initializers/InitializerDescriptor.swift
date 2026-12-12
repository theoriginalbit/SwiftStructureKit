//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

public enum InitializerFailableDescriptor: Sendable {
    /// Whether the initializer should be declared as `init?`.
    case optional

    /// Whether the initializer should be declared as `init!`.
    case forced
}

/// An initializer.
public struct InitializerDescriptor: Sendable {
    let storage: _InitializerStorage

    /// Creates an initializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - attributes: The attributes applied to the initializer.
    ///   - accessModifier: An optional access modifier for the initializer.
    ///   - failable: Whether the initializer should be declared as `init`, `init?`, or `init!`.
    ///   - parameters: The parameters accepted by the initializer.
    ///   - genericParameters: The generic parameters declared by the initializer.
    ///   - genericRequirements: The generic `where` requirements declared by the initializer.
    ///   - effects: The initializer's `async` and throwing specifiers.
    ///   - body: The statements in the initializer body.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        accessModifier: AccessModifierDescriptor? = nil,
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
            modifiersMutator: _FunctionDescriptorMutatorsList {
                _AccessModifierMutator(accessModifier)
            },
            failable: failable,
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            effectsMutator: .mutate(with: effects),
            body: CodeBlockDescriptor(body),
        )
    }

    init(copying descriptor: _InitializerStorage) {
        self.storage = descriptor
    }
}

extension InitializerDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: InitializerDescriptor) -> [T] {
        [.initializer(expression)]
    }
}
