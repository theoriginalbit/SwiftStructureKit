//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A property requirement declared by a protocol.
public struct ProtocolPropertyDescriptor: Sendable {
    /// The documentation comment attached to the protocol property definition, if any.
    public let comment: DocCommentDescriptor?

    /// The attributes applied to the property.
    public let attributes: [AttributeDescriptor]

    /// The name identifier of the protocol property.
    public let identifier: String

    /// The type reference of the protocol property.
    public let type: TypeReference

    /// The accessor specifiers for the protocol property.
    public let accessorSpecifier: ProtocolPropertyAccessorSpecifier

    /// Creates a protocol property requirement.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the property.
    ///   - attributes: Attributes applied to the property.
    ///   - identifier: The name of the property.
    ///   - type: The property's type.
    ///   - accessorSpecifier: The required property accessors.
    public init(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        identifier: String,
        type: TypeReference,
        accessorSpecifier: ProtocolPropertyAccessorSpecifier
    ) {
        self.comment = comment
        self.attributes = attributes
        self.identifier = identifier
        self.type = type
        self.accessorSpecifier = accessorSpecifier
    }
}

/// The accessors required by a protocol property.
public enum ProtocolPropertyAccessorSpecifier: Sendable {
    /// The property must be readable.
    case get

    /// The property must be readable and settable.
    case getSet

    /// The property must be borrowable.
    case borrow

    /// The property must support mutable borrowing.
    case borrowMutate
}

public extension ProtocolMemberDescriptor {
    /// Creates a protocol property requirement.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the property.
    ///   - attributes: Attributes applied to the property.
    ///   - identifier: The name of the property.
    ///   - type: The property's type.
    ///   - accessorSpecifier: The required property accessors.
    static func property(
        comment: DocCommentDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        identifier: String,
        type: TypeReference,
        accessorSpecifier: ProtocolPropertyAccessorSpecifier
    ) -> Self {
        Self.property(ProtocolPropertyDescriptor(
            comment: comment,
            attributes: attributes,
            identifier: identifier,
            type: type,
            accessorSpecifier: accessorSpecifier
        ))
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: ProtocolPropertyDescriptor) -> Result {
        [.property(expression)]
    }
}
