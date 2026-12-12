//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A result builder for composing type member declarations.
public typealias DeclarationBuilder = ArrayBuilder<DeclarationDescriptor>

/// A descriptor for a member of a type, such as a function or initializer.
public typealias DeclarationDescriptor = BaseDeclarationDescriptor<
    FunctionDescriptor,
    InitializerDescriptor,
    SubscriptDescriptor,
>

/// A descriptor for a member of a type, such as a function or initializer.
public enum BaseDeclarationDescriptor<
    Func: Sendable,
    Init: Sendable,
    Sub: Sendable,
>: Sendable {
    /// A member that is an actor, represented by its ``ActorDescriptor``.
    case `actor`(ActorDescriptor)

    /// A member that is a class, represented by its ``ClassDescriptor``.
    case `class`(ClassDescriptor)

    /// A deinitializer member of a `~Copyable` type, represented by its ``DeinitializerDescriptor``.
    case deinitializer(DeinitializerDescriptor)

    /// A member that is an enum, represented by its ``AnyEnumDescriptor``.
    case `enum`(AnyEnumDescriptor)

    /// A member that is a function, represented by its ``FunctionDescriptor``.
    case function(Func)

    /// A member that is an initializer, represented by its ``InitializerDescriptor``.
    case initializer(Init)

    /// A member that is an Xcode annotation, represented by its ``XcodeAnnotationCommentDescriptor``
    case xcodeAnnotation(XcodeAnnotationCommentDescriptor)

    /// A member that is a property, represented by its ``PropertyDescriptor``.
    case property(PropertyDescriptor)

    /// A member that is a protocol, represented by its ``ProtocolDescriptor``.
    case `protocol`(ProtocolDescriptor)

    /// A member that is a struct, represented by its ``StructDescriptor``.
    case `struct`(StructDescriptor)

    /// A member that is a subscript function, represented by its ``SubscriptDescriptor``
    case `subscript`(Sub)

    /// A member that is a typealias, represented by its ``TypealiasDescriptor``.
    case `typealias`(TypealiasDescriptor)
}
