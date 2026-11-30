//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A deinitializer.
public struct DeinitializerDescriptor: Sendable {
    /// The documentation comment attached to the deinitializer definition, if any.
    public let comment: DocCommentDescriptor?

    /// The body definition of the deinitializer.
    public let body: CodeBlockDescriptor

    /// Creates a deinitializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the deinitializer.
    ///   - body: The statements in the deinitializer body.
    public init(
        comment: DocCommentDescriptor? = nil,
        body: CodeBlockDescriptor = [],
    ) {
        self.comment = comment
        self.body = body
    }

    /// Creates a deinitializer signature.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the deinitializer.
    ///   - body: The statements in the deinitializer body.
    public init(
        comment: DocCommentDescriptor? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.init(comment: comment, body: CodeBlockDescriptor(body))
    }
}

public extension DeclarationDescriptor {
    /// Creates a member descriptor for an initializer.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the initializer's body.
    /// - Returns: A ``DeclarationDescriptor/initializer(_:)`` member descriptor configured as an initializer.
    static func deinitializer(
        comment: DocCommentDescriptor? = nil,
        body: CodeBlockDescriptor = [],
    ) -> Self {
        Self.deinitializer(DeinitializerDescriptor(
            comment: comment,
            body: body,
        ))
    }

    /// Creates a member descriptor for an initializer.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the initializer's body.
    /// - Returns: A ``DeclarationDescriptor/initializer(_:)`` member descriptor configured as an initializer.
    static func deinitializer(
        comment: DocCommentDescriptor? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) -> Self {
        Self.deinitializer(DeinitializerDescriptor(
            comment: comment,
            body: body,
        ))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: DeinitializerDescriptor) -> [T] {
        [.deinitializer(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a member descriptor for an initializer.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the initializer's body.
    /// - Returns: A ``DeclarationDescriptor/initializer(_:)`` member descriptor configured as an initializer.
    static func deinitializer(
        comment: DocCommentDescriptor? = nil,
        body: CodeBlockDescriptor = [],
    ) -> Self {
        Self.deinitializer(DeinitializerDescriptor(
            comment: comment,
            body: body,
        ))
    }

    /// Creates a member descriptor for an initializer.
    ///
    /// - Parameters:
    ///   - comment: An optional documentation comment for the initializer.
    ///   - body: A ``CodeBlockBuilder`` closure that produces the statements making up the initializer's body.
    /// - Returns: A ``DeclarationDescriptor/initializer(_:)`` member descriptor configured as an initializer.
    static func deinitializer(
        comment: DocCommentDescriptor? = nil,
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) -> Self {
        Self.deinitializer(DeinitializerDescriptor(
            comment: comment,
            body: body,
        ))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: DeinitializerDescriptor) -> [T] {
        [.deinitializer(expression)]
    }
}
