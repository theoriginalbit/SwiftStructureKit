//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A result builder for composing type member declarations.
public typealias ActorDeclarationBuilder = ArrayBuilder<ActorDeclarationDescriptor>

/// A descriptor for a member of a type, such as a function or initializer.
public typealias ActorDeclarationDescriptor = BaseDeclarationDescriptor<
    ActorFunctionDescriptor,
    InitializerDescriptor,
    ActorSubscriptDescriptor,
>
