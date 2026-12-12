//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A result builder for composing the top-level declarations of a ``SwiftFile``
public typealias TopLevelDeclarationBuilder = ArrayBuilder<TopLevelDeclarationDescriptor>

/// A declaration that can appear at the top-level of a ``SwiftFile``.
///
/// Most declarations are valid both at the file scope and as a member of a type; declared in
/// ``DeclarationDescriptor``. Extensions, however, can only appear at the file scope, so
/// have no counterpart in `DeclarationDescriptor`.
public enum TopLevelDeclarationDescriptor: Sendable {
    /// A member that is an actor, represented by its ``ActorDescriptor``.
    case `actor`(ActorDescriptor)

    /// A member that is a class, represented by its ``ClassDescriptor``.
    case `class`(ClassDescriptor)

    /// Not truely a statement, but allows for simple addition to a ``CodeBlockDescriptor``
    case comment(InlineCommentDescriptor)

    /// A compiler control directive, such as a diagnostic directive or conditional compilation block.
    case compilerControl(TopLevelCompilerControlDescriptor)

    /// A member that is an enum, represented by its ``AnyEnumDescriptor``.
    case `enum`(AnyEnumDescriptor)

    /// An extension of an existing type, represented by its ``ExtensionDescriptor``.
    case `extension`(ExtensionDescriptor)

    /// A member that is a function, represented by its ``FunctionDescriptor``.
    case function(FunctionDescriptor)

    /// A module import.
    ///
    /// Use ``SwiftFile/imports`` for imports at the top of a file and this delcaration
    /// inside `#if` blocks (``TopLevelCompilerConditionalIfDescriptor``).
    case `import`(ImportDescriptor)

    /// A member that is an Xcode annotation, represented by its ``XcodeAnnotationCommentDescriptor``
    case xcodeAnnotation(XcodeAnnotationCommentDescriptor)

    /// A member that is a property, represented by its ``PropertyDescriptor``.
    case property(PropertyDescriptor)

    /// A member that is a protocol, represented by its ``ProtocolDescriptor``.
    case `protocol`(ProtocolDescriptor)

    /// A member that is a struct, represented by its ``StructDescriptor``.
    case `struct`(StructDescriptor)

    /// A member that is a typealias, represented by its ``TypealiasDescriptor``.
    case `typealias`(TypealiasDescriptor)
}

public extension TopLevelDeclarationDescriptor {
    static func `import`(
        _ moduleName: String,
        submodule: String? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        kind: ImportDescriptor.Kind? = nil,
    ) -> Self {
        .import(ImportDescriptor(
            moduleName,
            submodule: submodule,
            accessModifier: accessModifier,
            attributes: attributes,
            kind: kind
        ))
    }
}
