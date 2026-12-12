//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An inline comment.
public struct InlineCommentDescriptor: Sendable {
    /// The text of the inline comment.
    public let value: String

    /// Creates an inline comment from its text.
    ///
    /// - Parameter value: The comment text.
    public init(_ value: String) {
        self.value = value
    }
}

extension InlineCommentDescriptor: ExpressibleByStringLiteral {
    public init(stringLiteral value: StringLiteralType) {
        self.value = value
    }
}

extension InlineCommentDescriptor: ExpressibleByStringInterpolation {}

extension InlineCommentDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        writer.writeLine(value, prefix: "// ")
    }
}

extension ArrayBuilder where T == StatementDescriptor {
    public static func buildExpression(_ expression: InlineCommentDescriptor) -> Result {
        [.comment(expression)]
    }
}

extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    public static func buildExpression(_ expression: InlineCommentDescriptor) -> Result {
        [.comment(expression)]
    }
}
