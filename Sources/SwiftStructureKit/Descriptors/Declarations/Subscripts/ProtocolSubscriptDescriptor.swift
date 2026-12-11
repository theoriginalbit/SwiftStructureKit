//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A subscript signature descriptor.
public struct ProtocolSubscriptDescriptor: Sendable {
    let storage: _SubscriptStorage

    /// Creates a subscript function signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - isStatic: Whether the subscript is statically accessible.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    ///   - effects: The `get` body's `async` and throwing specifiers.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        returns: TypeReference = .void,
        effects: EffectSpecifiers<ThrowingSpecifier> = .none,
    ) {
        storage = _SubscriptStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _FunctionDescriptorMutatorsList {
                if isStatic {
                    _StaticKeywordMutator()
                }
            },
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            returns: returns,
            kind: .signature(.effects(effects))
        )
    }

    /// Creates a subscript function signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the function.
    ///   - attributes: The attributes applied to the function.
    ///   - isStatic: Whether the subscript is statically accessible.
    ///   - parameters: The parameters accepted by the function.
    ///   - genericParameters: The generic parameters declared by the function.
    ///   - genericRequirements: The generic `where` requirements declared by the function.
    ///   - returns: A ``TypeReference`` describing the subscripts's return type.
    ///   - hasSetter: The statements in the subscript `set` body.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        isStatic: Bool = false,
        parameters: ParametersList = [],
        genericParameters: [GenericParameterDescriptor] = [],
        genericRequirements: [TypeConstraintDescriptor] = [],
        returns: TypeReference = .void,
        hasSetter: Bool,
    ) {
        storage = _SubscriptStorage(
            comment: comment,
            attributes: attributes,
            modifiersMutator: _FunctionDescriptorMutatorsList {
                if isStatic {
                    _StaticKeywordMutator()
                }
            },
            parameters: parameters,
            genericParameters: genericParameters,
            genericRequirements: genericRequirements,
            returns: returns,
            kind: .signature(.setter(hasSetter))
        )
    }

    init(copying descriptor: _SubscriptStorage) {
        self.storage = _SubscriptStorage(
            comment: descriptor.comment,
            attributes: descriptor.attributes,
            modifiersMutator: descriptor.modifiersMutator?.stripProtocolInvalidModifiers(),
            parameters: descriptor.parameters,
            genericParameters: descriptor.genericParameters,
            genericRequirements: descriptor.genericRequirements,
            returns: descriptor.returns,
            kind: descriptor.kind
        )
    }
}

extension ProtocolSubscriptDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

public extension ArrayBuilder<ProtocolMemberDescriptor> {
    static func buildExpression(_ expression: ProtocolSubscriptDescriptor) -> [T] {
        [.subscript(expression)]
    }

    static func buildExpression(_ expression: SubscriptDescriptor) -> [T] {
        [.subscript(ProtocolSubscriptDescriptor(copying: expression.storage))]
    }
}
