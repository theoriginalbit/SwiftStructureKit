//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// A documentation comment.
public struct DocCommentDescriptor: Sendable {
    /// The text of the documentation comment, without comment delimiters.
    public let value: String

    /// Creates a documentation comment from its text.
    ///
    /// - Parameter value: The documentation text.
    public init(_ value: String) {
        self.value = value
    }
}

extension DocCommentDescriptor: ExpressibleByStringLiteral {
    public init(stringLiteral value: StringLiteralType) {
        self.init(value)
    }
}

extension DocCommentDescriptor: ExpressibleByStringInterpolation {}

extension DocCommentDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        if value.isEmpty {
            writer.writeLine("///")
        } else {
            writer.writeLine(value, prefix: "/// ")
        }
    }

    public func render(with parameters: ParametersList, to writer: inout CodeWriter) {
        render(to: &writer)

        // As long as one parameter has a comment, the parameters comment list will be generated
        guard parameters.contains(where: { $0.comment != nil }) else { return }

        writer.writeLine("///")
        if parameters.count == 1, let param = parameters.first, let comment = param.comment {
            writer.writeLine("- Parameter \(SwiftIdentifier.sanitized(param.identifier, position: .documentation)): \(comment.value)", prefix: "/// ")
        } else {
            writer.writeLine("/// - Parameters:")
            for param in parameters {
                // The parameter will get rendered into the list, whether it has a comment or not, to guarantee
                // valid DocC is generated.
                let name = SwiftIdentifier.sanitized(param.identifier, position: .documentation)
                if let comment = param.comment?.value, !comment.isEmpty {
                    writer.writeLine("- \(name): \(comment)", prefix: "///   ")
                } else {
                    writer.writeLine("- \(name):", prefix: "///   ")
                }
            }
        }
    }
}
