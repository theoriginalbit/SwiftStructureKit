//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A declaration that can appear as a protocol member.
public enum ProtocolMemberDescriptor: Sendable {
    /// An associated type requirement.
    case `associatedtype`(ProtocolAssociatedtypeDescriptor)

    /// A function requirement.
    case function(FunctionSignatureDescriptor)

    /// An initializer requirement.
    case initializer(InitializerSignatureDescriptor)

    /// A property requirement.
    case property(ProtocolPropertyDescriptor)

    /// A subscript requirement.
    case `subscript`(SubscriptSignatureDescriptor)

    /// A typealias declaration.
    case `typealias`(ProtocolTypealiasDescriptor)
}

/// A result builder for assembling protocol member declarations.
public typealias ProtocolMemberBuilder = ArrayBuilder<ProtocolMemberDescriptor>
