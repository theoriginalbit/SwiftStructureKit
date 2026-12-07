//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An Xcode annotation comment (`MARK`, `FIXME`, `TODO`), optionally with
/// separator lines.
///
/// > Grammar:
/// > As described by [Add code annotations to the jump bar and minimap](https://help.apple.com/xcode/mac/current/en.lproj/dev86a148f73.html)
public struct XcodeAnnotationCommentDescriptor: Sendable {
    /// The annotation keyword.
    public enum Kind: Sendable {
        /// `// MARK:`
        case mark

        /// `// FIXME:`
        case fixMe

        /// `// TODO:`
        case todo
    }

    /// Where to draw a separator line (`-`) relative to the annotation text.
    public struct SeparatorLine: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        /// A separator line above the text.
        public static let above = SeparatorLine(rawValue: 1 << 0)

        /// A separator line below the text.
        public static let below = SeparatorLine(rawValue: 1 << 1)

        /// No separator lines.
        public static let none: SeparatorLine = []

        /// Separator lines above and below the text.
        public static let aboveAndBelow: SeparatorLine = [.above, .below]
    }

    /// The annotation keyword.
    public let kind: Kind

    /// The optional text displayed in the annotation.
    public let value: String?

    /// Where to render separator lines around the text.
    public let separator: SeparatorLine

    /// Creates an annotation comment.
    ///
    /// - Parameters:
    ///   - kind: The annotation keyword.
    ///   - value: The optional text to display.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    public init(_ kind: Kind, _ value: String?, separator: SeparatorLine = .none) {
        self.kind = kind
        self.value = value
        self.separator = separator
    }
}

public extension DeclarationDescriptor {
    /// Creates a `MARK:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional mark text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `MARK:` comment.
    static func mark(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.mark, value, separator: separator))
    }

    /// Creates a `FIXME:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional FIXME text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `FIXME:` comment.
    static func fixMe(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.fixMe, value, separator: separator))
    }

    /// Creates a `TODO:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional TODO text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `TODO:` comment.
    static func todo(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.todo, value, separator: separator))
    }
}

public extension ArrayBuilder<DeclarationDescriptor> {
    static func buildExpression(_ expression: XcodeAnnotationCommentDescriptor) -> [T] {
        [.mark(expression)]
    }
}

public extension ClassDeclarationDescriptor {
    /// Creates a `MARK:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional mark text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `MARK:` comment.
    static func mark(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.mark, value, separator: separator))
    }

    /// Creates a `FIXME:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional FIXME text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `FIXME:` comment.
    static func fixMe(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.fixMe, value, separator: separator))
    }

    /// Creates a `TODO:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional TODO text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `TODO:` comment.
    static func todo(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.todo, value, separator: separator))
    }
}

public extension ArrayBuilder<ClassDeclarationDescriptor> {
    static func buildExpression(_ expression: XcodeAnnotationCommentDescriptor) -> [T] {
        [.mark(expression)]
    }
}

public extension TopLevelDeclarationDescriptor {
    /// Creates a `MARK:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional mark text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `MARK:` comment.
    static func mark(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.mark, value, separator: separator))
    }

    /// Creates a `FIXME:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional FIXME text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `FIXME:` comment.
    static func fixMe(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.fixMe, value, separator: separator))
    }

    /// Creates a `TODO:` comment member.
    ///
    /// - Parameters:
    ///   - value: The optional TODO text.
    ///   - separator: Where to render separator lines. Defaults to `.none`.
    /// - Returns: A member containing the `TODO:` comment.
    static func todo(
        _ value: String?,
        separator: XcodeAnnotationCommentDescriptor.SeparatorLine = .none,
    ) -> Self {
        Self.mark(XcodeAnnotationCommentDescriptor(.todo, value, separator: separator))
    }
}

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: XcodeAnnotationCommentDescriptor) -> [T] {
        [.mark(expression)]
    }
}
