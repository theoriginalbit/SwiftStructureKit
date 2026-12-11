//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A typealias declaration within a protocol.
public struct ProtocolTypealiasDescriptor: Sendable {
    let storage: _TypealiasStorage

    /// Creates a typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - comment: An optional documentation comment for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    public init(
        _ name: String,
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
    ) {
        storage = _TypealiasStorage(
            comment: comment,
            attributes: attributes,
            accessModifier: nil,
            identifier: name,
            genericParameters: genericParameters,
            assignedType: assignedType,
        )
    }

    /// Creates a typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - comment: An optional documentation comment for the alias.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    public init(
        _ name: String,
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
    ) {
        storage = _TypealiasStorage(
            comment: comment,
            attributes: attributes,
            accessModifier: nil,
            identifier: name,
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedType),
        )
    }

    init(copying descriptor: _TypealiasStorage) {
        self.storage = _TypealiasStorage(
            comment: descriptor.comment,
            attributes: descriptor.attributes,
            accessModifier: nil,
            identifier: descriptor.identifier,
            genericParameters: descriptor.genericParameters,
            assignedType: descriptor.assignedType,
        )
    }
}

extension ProtocolTypealiasDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        storage.render(to: &writer)
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: ProtocolTypealiasDescriptor) -> Result {
        [.typealias(expression)]
    }

    static func buildExpression(_ expression: TypealiasDescriptor) -> [T] {
        [.typealias(ProtocolTypealiasDescriptor(copying: expression.storage))]
    }
}
