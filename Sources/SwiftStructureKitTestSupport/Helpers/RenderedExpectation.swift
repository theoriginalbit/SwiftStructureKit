//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing

/// An expected value that remembers where it was written in the test source.
///
/// Pass this to `expectRendered(_:equals:)` so that diff failures are reported at the
/// corresponding line of the expected string literal instead of at the assertion call.
///
/// By default the literal's first line is assumed to be the line after the
/// `RenderedExpectation(` call. If it starts elsewhere, supply a `lineOffset`.
///
/// ```swift
/// expectRendered(output, equals: RenderedExpectation("""
///     struct Foo {
///         var a: Int
///     }
///     """))
///
/// // Literal begins on its own line, one below the initializer call:
/// expectRendered(output, equals: RenderedExpectation(
///     """
///     struct Foo {
///         var a: Int
///     }
///     """,
///     lineOffset: 1
/// ))
///
/// // Can be declared elsewhere and will still be reported accurately.
/// let expected = RenderedExpectation(
///     """
///     struct Foo {
///         var a: Int
///     }
///     """,
///     lineOffset: 1
/// )
/// expectRendered(output, equals: expected)
/// ```
///
/// - Important: Line mapping does not account for `\` line continuations inside the literal;
///   later diffs will be reported at shifted lines.
public struct RenderedExpectation<Value: ConvertibleToData> {
    /// The expected value.
    public let expectation: Value

    /// The location of the `RenderedExpectation` initializer call, offset by the `lineOffset`,
    /// used as the anchor for mapping diff lines back into the literal.
    public let sourceLocation: SourceLocation

    /// Creates an expectation that records where it was written.
    ///
    /// - Parameters:
    ///   - expectation: The expected value, typically a multi-line string literal.
    ///   - lineOffset: Extra lines to shift reported locations by, for when the literal
    ///                 doesn't start on the line after this call. Defaults to `0`.
    ///   - sourceLocation: The location of this call. Captured automatically.
    public init(
        _ expectation: Value,
        lineOffset: Int = 0,
        sourceLocation: SourceLocation = #_sourceLocation,
    ) {
        self.expectation = expectation
        self.sourceLocation = sourceLocation.shifted(byLines: lineOffset)
    }
}

extension SourceLocation {
    /// `line` is 1-based within the string literal's content.
    /// Assumes `"""` opens on the same line as the `RenderedExpectation(` call.
    func shifted(byLines lines: Int) -> SourceLocation {
        SourceLocation(
            fileID: fileID,
            filePath: filePath,
            line: line + lines,
            column: 1
        )
    }
}
