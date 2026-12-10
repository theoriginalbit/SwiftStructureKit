//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum CommentRenderer {
    static func render(_ descriptor: XcodeAnnotationCommentDescriptor, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            writer.write("//")
            switch descriptor.kind {
            case .mark: writer.write("MARK")
            case .fixMe: writer.write("FIXME")
            case .todo: writer.write("TODO")
            }
            writer.write(.Postfix.colon)
            if descriptor.separator.contains(.above) {
                writer.write(.minus)
            }
            if let value = descriptor.value, !value.isEmpty {
                // A MARK comment is only recognised by Xcode when it occupies a single line, so
                // any embedded newlines are escaped to avoid source issues
                writer.write(escapingNewlines(in: value))
            }
            if descriptor.separator.contains(.below) {
                writer.write(.minus)
            }
        }
    }

    static func render(_ descriptor: InlineCommentDescriptor, to writer: inout CodeWriter) {
        writer.writeLine(descriptor.value, prefix: "// ")
    }

    static func render(_ descriptor: DocCommentDescriptor?, to writer: inout CodeWriter) {
        guard let descriptor else { return }
        if descriptor.value.isEmpty {
            writer.writeLine("///")
        } else {
            writer.writeLine(descriptor.value, prefix: "/// ")
        }
    }

    static func renderDocComment(
        _ comment: DocCommentDescriptor?,
        with parameters: ParametersList,
        to writer: inout CodeWriter,
    ) {
        guard let comment else { return }
        CommentRenderer.render(comment, to: &writer)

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

    private static func escapingNewlines(in value: String) -> String {
        guard value.contains(where: \.isNewline) else { return value }

        var result = ""
        result.reserveCapacity(value.utf8.count + 8)
        for character in value {
            if character.isNewline {
                result += "\\n"
            } else {
                result.append(character)
            }
        }
        return result
    }
}
