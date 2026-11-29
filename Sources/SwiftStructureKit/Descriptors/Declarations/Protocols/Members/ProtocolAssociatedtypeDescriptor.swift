//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An associated type requirement declared by a protocol.
public struct ProtocolAssociatedtypeDescriptor: Sendable {
    /// A constraint applied to an associated type.
    public enum Kind: Sendable {
        /// The associated type conforms to the specified type.
        case conformsTo(TypeComposition)

        /// The associated type defaults to the specified type when a conformer does not
        /// provide one (`associatedtype T = Int`).
        case defaultType(TypeReference)
    }

    /// The associated type's name.
    public let name: String

    /// The associated type's conformance requirement or default type, if any.
    public let kind: Kind?

    /// Whether this associated type is a primary associated type.
    public let isPrimary: Bool

    init(_name: String, kind: Kind?, isPrimary: Bool) {
        self.name = _name
        self.kind = kind
        self.isPrimary = isPrimary
    }
}

public extension ProtocolAssociatedtypeDescriptor {
    /// Creates an unconstrained associated type requirement.
    ///
    /// - Parameter name: The associated type's name.
    init(_ name: String) {
        self.init(
            _name: name,
            kind: nil,
            isPrimary: false
        )
    }

    /// Creates an associated type requirement constrained to conform to a type.
    ///
    /// - Parameters:
    ///   - name: The associated type's name.
    ///   - other: The type the associated type must conform to.
    ///   - isPrimary: Whether this is a primary associated type.
    init(_ name: String, conformsTo other: TypeReference, isPrimary: Bool = false) {
        self.init(
            _name: name,
            kind: .conformsTo(TypeComposition(other)),
            isPrimary: isPrimary
        )
    }

    /// Creates an associated type requirement constrained to conform to a type.
    ///
    /// - Parameters:
    ///   - name: The associated type's identifier.
    ///   - others: The types the associated type must conform to.
    ///   - isPrimary: Whether this is a primary associated type.
    init(_ name: String, conformsTo others: [TypeReference], isPrimary: Bool = false) {
        self.init(
            _name: name,
            kind: .conformsTo(TypeComposition(others)),
            isPrimary: isPrimary
        )
    }

    /// Creates an associated type requirement constrained to conform to a type composition.
    ///
    /// - Parameters:
    ///   - name: The associated type's name.
    ///   - constraint: The type composition the associated type must conform to.
    ///   - isPrimary: Whether this is a primary associated type.
    init(_ name: String, conformsTo constraint: TypeComposition, isPrimary: Bool = false) {
        self.init(
            _name: name,
            kind: .conformsTo(constraint),
            isPrimary: isPrimary
        )
    }

    /// Creates an associated type requirement with a default type.
    ///
    /// - Parameters:
    ///   - name: The associated type's name.
    ///   - defaultType: The type the associated type must be identical to.
    ///   - isPrimary: Whether this is a primary associated type.
    init(_ name: String, defaultType: TypeReference, isPrimary: Bool = false) {
        self.init(
            _name: name,
            kind: .defaultType(defaultType),
            isPrimary: isPrimary
        )
    }
}

public extension ProtocolMemberDescriptor {
    /// Creates an unconstrained associated type requirement.
    ///
    /// - Parameter name: The associated type's name.
    static func `associatedtype`(_ name: String) -> Self {
        Self.associatedtype(ProtocolAssociatedtypeDescriptor(name))
    }

    /// Creates an associated type requirement constrained to conform to a type.
    ///
    /// - Parameters:
    ///   - name: The associated type's name.
    ///   - other: The type the associated type must conform to.
    ///   - isPrimary: Whether this is a primary associated type.
    static func `associatedtype`(
        _ name: String,
        conformsTo other: TypeReference,
        isPrimary: Bool = false,
    ) -> Self {
        Self.associatedtype(ProtocolAssociatedtypeDescriptor(
            name,
            conformsTo: TypeComposition(other),
            isPrimary: isPrimary
        ))
    }

    /// Creates an associated type requirement constrained to conform to a type.
    ///
    /// - Parameters:
    ///   - name: The associated type's identifier.
    ///   - others: The types the associated type must conform to.
    ///   - isPrimary: Whether this is a primary associated type.
    static func `associatedtype`(
        _ name: String,
        conformsTo others: [TypeReference],
        isPrimary: Bool = false,
    ) -> Self {
        Self.associatedtype(ProtocolAssociatedtypeDescriptor(
            name,
            conformsTo: TypeComposition(others),
            isPrimary: isPrimary
        ))
    }

    /// Creates an associated type requirement constrained to conform to a type composition.
    ///
    /// - Parameters:
    ///   - name: The associated type's name.
    ///   - constraint: The type composition the associated type must conform to.
    ///   - isPrimary: Whether this is a primary associated type.
    static func `associatedtype`(
        _ name: String,
        conformsTo constraint: TypeComposition,
        isPrimary: Bool = false,
    ) -> Self {
        Self.associatedtype(ProtocolAssociatedtypeDescriptor(
            name,
            conformsTo: constraint,
            isPrimary: isPrimary
        ))
    }

    /// Creates an associated type requirement with a default type.
    ///
    /// - Parameters:
    ///   - name: The associated type's name.
    ///   - defaultType: The type the associated type must be identical to.
    ///   - isPrimary: Whether this is a primary associated type.
    static func `associatedtype`(
        _ name: String,
        defaultType: TypeReference,
        isPrimary: Bool = false,
    ) -> Self {
        Self.associatedtype(ProtocolAssociatedtypeDescriptor(
            name,
            defaultType: defaultType,
            isPrimary: isPrimary
        ))
    }
}

extension ArrayBuilder<ProtocolMemberDescriptor> {
    public static func buildExpression(_ expression: ProtocolAssociatedtypeDescriptor) -> Result {
        [.associatedtype(expression)]
    }
}
