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
        @CodeBlockBuilder body: () -> [StatementDescriptor],
    ) {
        self.comment = comment
        self.body = CodeBlockDescriptor(body)
    }
}

extension DeinitializerDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        CommentRenderer.render(comment, to: &writer)

        writer.writeLine { writer in
            writer.write("deinit")
            writer.block(body)
        }
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: DeinitializerDescriptor) -> [T] {
        [.deinitializer(expression)]
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: DeinitializerDescriptor) -> [T] {
        [.deinitializer(expression)]
    }
}
