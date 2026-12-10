//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ExpressionRenderer {
    static func render(_ expression: ExpressionDescriptor, to writer: inout CodeWriter) {
        switch expression {
        case let .literal(literal):
            CodeRenderingSupport.renderLiteral(literal, into: &writer)

        case let .identifier(identifier):
            writer.write(CodeRenderingSupport.renderedIdentifier(identifier))

        case let .raw(value):
            writer.write(value)

        case let .functionCall(descriptor):
            renderFunctionCall(descriptor, argumentDelimiter: .paren, to: &writer)

        case let .memberAccess(descriptor):
            renderMemberAccess(descriptor, to: &writer)

        case let .inOut(expression):
            writer.write(.Prefix.ampersand)
            render(expression, to: &writer)

        case let .forcedValue(expression):
            render(expression, to: &writer)
            writer.write(.Postfix.exclamationMark)

        case let .optionalChaining(expression):
            render(expression, to: &writer)
            writer.write(.Postfix.questionMark)

        case let .tuple(descriptor):
            renderTuple(descriptor, to: &writer)

        case let .nilCoalescing(descriptor):
            renderNilCoalescing(descriptor, to: &writer)

        case let .parenthesized(descriptor):
            renderParenthesized(descriptor, when: true, to: &writer)

        case let .if(descriptor):
            renderIfConditional(descriptor.branches, to: &writer)

        case let .ifElse(descriptor):
            renderIfConditional(descriptor.branches, elseBody: descriptor.elseBody, to: &writer)

        case let .try(descriptor):
            renderTry(descriptor, to: &writer)

        case let .await(expression):
            renderAwait(expression, to: &writer)

        case let .typeCast(descriptor):
            renderTypeCast(descriptor, to: &writer)

        case let .postfixSelf(descriptor):
            renderPostfixSelf(descriptor, to: &writer)

        case let .subscript(descriptor):
            renderFunctionCall(descriptor, argumentDelimiter: .bracket, to: &writer)
        }
    }

    private static func renderFunctionCall(
        _ descriptor: FunctionCallDescriptor,
        argumentDelimiter: ArgumentDelimiter,
        to writer: inout CodeWriter
    ) {
        render(descriptor.calledExpression, to: &writer)
        writer.write(argumentDelimiter.left)

        var iterator = descriptor.arguments.makeIterator()
        if let first = iterator.next() {
            renderArgument(first, to: &writer)
            while let next = iterator.next() {
                writer.write(.comma)
                renderArgument(next, to: &writer)
            }
        }
        writer.write(argumentDelimiter.right)
    }

    private static func renderArgument(_ argument: Argument, to writer: inout CodeWriter) {
        if let label = argument.label {
            writer.write(SwiftIdentifier.sanitized(label, position: .argumentLabel))
            writer.write(.Postfix.colon)
        }
        render(argument.value, to: &writer)
    }

    private static func renderMemberAccess(_ descriptor: MemberAccessDescriptor, to writer: inout CodeWriter) {
        if let left = descriptor.left {
            render(left, to: &writer)
            writer.write(.period)
        } else {
            writer.write(.Prefix.period)
        }
        writer.write(SwiftIdentifier.sanitized(descriptor.right, position: .memberAccess))
    }

    private static func renderTuple(_ descriptor: TupleExpressionDescriptor, to writer: inout CodeWriter) {
        writer.write(.Prefix.leftParen)
        var iterator = descriptor.elements.makeIterator()
        if let first = iterator.next() {
            renderTupleElement(first, to: &writer)
            while let next = iterator.next() {
                writer.write(.comma)
                renderTupleElement(next, to: &writer)
            }
        }
        writer.write(.rightParen)
    }

    private static func renderTupleElement(_ descriptor: TupleExpressionDescriptor.TupleElement, to writer: inout CodeWriter) {
        if let label = descriptor.label {
            writer.write(SwiftIdentifier.sanitized(label, position: .argumentLabel))
            writer.write(.Postfix.colon)
        }
        render(descriptor.value, to: &writer)
    }

    private static func renderNilCoalescing(_ descriptor: NilCoalescingDescriptor, to writer: inout CodeWriter) {
        render(descriptor.left, to: &writer)
        writer.write(.Operator.nilCoalescing)
        render(descriptor.right, to: &writer)
    }

    private static func renderIfConditional(_ branches: [IfExpressionDescriptor.Branch], elseBody: ExpressionDescriptor? = nil, to writer: inout CodeWriter) {
        // The whole chain is one logical line: each block's closing
        // brace is followed by the next `else` on the same physical line.
        var iterator = branches.makeIterator()
        if let first = iterator.next() {
            renderIfConditional(branch: first, to: &writer)
            while let next = iterator.next() {
                writer.write("else")
                renderIfConditional(branch: next, to: &writer)
            }
        }

        if let elseBody {
            writer.write("else")
            writer.block { writer in
                writer.writeLine { writer in
                    render(elseBody, to: &writer)
                }
            }
        }
    }

    private static func renderIfConditional(branch: IfExpressionDescriptor.Branch, to writer: inout CodeWriter) {
        writer.write("if")
        render(branch.condition, to: &writer)
        writer.block { writer in
            writer.writeLine { writer in
                render(branch.body, to: &writer)
            }
        }
    }

    private static func renderTry(_ descriptor: TryDescriptor, to writer: inout CodeWriter) {
        writer.write("try")
        switch descriptor.variant {
        case .none:
            break

        case .optional:
            writer.write(.Postfix.questionMark)

        case .forced:
            writer.write(.Postfix.exclamationMark)
        }
        render(descriptor.expression, to: &writer)
    }

    private static func renderAwait(_ expression: ExpressionDescriptor, to writer: inout CodeWriter) {
        writer.write("await")
        render(expression, to: &writer)
    }

    private static func renderParenthesized(_ expression: ExpressionDescriptor, when needsGrouping: Bool, to writer: inout CodeWriter) {
        guard needsGrouping else {
            return render(expression, to: &writer)
        }
        writer.write(.Prefix.leftParen)
        render(expression, to: &writer)
        writer.write(.rightParen)
    }

    private static func renderTypeCast(_ descriptor: TypeCastingOperatorDescriptor, to writer: inout CodeWriter) {
        render(descriptor.expression, to: &writer)
        switch descriptor.kind {
        case .is:
            writer.write("is")
        case let .as(variant):
            writer.write("as")
            switch variant {
            case .none: break
            case .optionally:
                writer.write(.Postfix.questionMark)
            case .forced:
                writer.write(.Postfix.exclamationMark)
            }
        }
        writer.write(CodeRenderingSupport.renderedType(descriptor.type))
    }

    private static func renderPostfixSelf(_ descriptor: ExpressionDescriptor, to writer: inout CodeWriter) {
        render(descriptor, to: &writer)
        writer.write(.period)
        writer.write("self")
    }
}

private struct ArgumentDelimiter {
    let left: Punctuation
    let right: Punctuation

    private init(left: Punctuation, right: Punctuation) {
        self.left = left
        self.right = right
    }
    /// `(` and `)`
    static let paren = Self(left: .leftParen, right: .rightParen)
    /// `[` and `]`
    static let bracket = Self(left: .leftBracket, right: .rightBracket)
}
