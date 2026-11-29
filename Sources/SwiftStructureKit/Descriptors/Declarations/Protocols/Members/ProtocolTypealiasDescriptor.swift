//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A typealias declaration within a protocol.
public struct ProtocolTypealiasDescriptor: Sendable {
    let descriptor: TypealiasDescriptor

    /// The alias name.
    public var name: String { descriptor.name }

    /// The generic parameters declared by the alias.
    public var genericParameters: [GenericParameterDescriptor] { descriptor.genericParameters }

    /// The type this alias refers to.
    public var assignedType: TypeComposition { descriptor.assignedType }

    init(_descriptor descriptor: TypealiasDescriptor) {
        self.descriptor = descriptor
    }
}

public extension ProtocolTypealiasDescriptor {
    /// Creates a protocol typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    init(
        _ name: String,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
    ) {
        self.init(_descriptor: TypealiasDescriptor(
            name,
            attributes: attributes,
            genericParameters: genericParameters,
            assignedType: assignedType
        ))
    }

    /// Creates a protocol typealias referring to a composition of types (`A & B`).
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedTypes: The types composed by the alias.
    init(
        _ name: String,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedTypes: TypeReference...,
    ) {
        self.init(_descriptor: TypealiasDescriptor(
            name,
            attributes: attributes,
            genericParameters: genericParameters,
            assignedTypes: assignedTypes
        ))
    }

    /// Creates a protocol typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    init(
        _ name: String,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
    ) {
        self.init(_descriptor: TypealiasDescriptor(
            name,
            attributes: attributes,
            genericParameters: genericParameters,
            assignedType: assignedType
        ))
    }
}

public extension ProtocolMemberDescriptor {
    /// Creates a protocol typealias referring to a single type.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type the alias refers to.
    static func `typealias`(
        _ name: String,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeReference,
    ) -> Self {
        Self.typealias(ProtocolTypealiasDescriptor(_descriptor: TypealiasDescriptor(
            name,
            attributes: attributes,
            genericParameters: genericParameters,
            assignedType: assignedType
        )))
    }

    /// Creates a protocol typealias referring to a composition of types (`A & B`).
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedTypes: The types composed by the alias.
    static func `typealias`(
        _ name: String,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedTypes: TypeReference...,
    ) -> Self {
        Self.typealias(ProtocolTypealiasDescriptor(_descriptor: TypealiasDescriptor(
            name,
            attributes: attributes,
            genericParameters: genericParameters,
            assignedTypes: assignedTypes
        )))
    }

    /// Creates a protocol typealias referring to a type composition.
    ///
    /// - Parameters:
    ///   - name: The alias name.
    ///   - attributes: Attributes applied to the alias.
    ///   - genericParameters: The generic parameters declared by the alias.
    ///   - assignedType: The type composition the alias refers to.
    static func `typealias`(
        _ name: String,
        attributes: [AttributeDescriptor] = [],
        genericParameters: [GenericParameterDescriptor] = [],
        assignedType: TypeComposition,
    ) -> Self {
        Self.typealias(ProtocolTypealiasDescriptor(_descriptor: TypealiasDescriptor(
            name,
            attributes: attributes,
            genericParameters: genericParameters,
            assignedType: assignedType
        )))
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: ProtocolTypealiasDescriptor) -> Result {
        [.typealias(expression)]
    }
}
