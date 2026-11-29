//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ExpressionRenderer {
    static func render(_ expression: ExpressionDescriptor, to writer: inout LineWriter) {
        switch expression {
        case let .literal(literal):
            CodeRenderingSupport.renderLiteral(literal, into: &writer)

        case let .identifier(identifier):
            writer.token(CodeRenderingSupport.renderedIdentifier(identifier))

        case let .raw(value):
            writer.token(value)

        case let .functionCall(descriptor):
            renderFunctionCall(descriptor, argumentDelimiter: .paren, to: &writer)

        case let .memberAccess(descriptor):
            renderMemberAccess(descriptor, to: &writer)

        case let .inOut(expression):
            writer.punctuation(.Prefix.ampersand)
            render(expression, to: &writer)

        case let .forcedValue(expression):
            render(expression, to: &writer)
            writer.punctuation(.Postfix.exclamationMark)

        case let .optionalChaining(expression):
            render(expression, to: &writer)
            writer.punctuation(.Postfix.questionMark)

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
        to writer: inout LineWriter
    ) {
        render(descriptor.calledExpression, to: &writer)
        writer.punctuation(argumentDelimiter.left)

        var iterator = descriptor.arguments.makeIterator()
        if let first = iterator.next() {
            renderArgument(first, to: &writer)
            while let next = iterator.next() {
                writer.punctuation(.comma)
                renderArgument(next, to: &writer)
            }
        }
        writer.punctuation(argumentDelimiter.right)
    }

    private static func renderArgument(_ argument: Argument, to writer: inout LineWriter) {
        if let label = argument.label {
            writer.token(SwiftIdentifier.sanitized(label, position: .argumentLabel))
            writer.punctuation(.Postfix.colon)
        }
        render(argument.value, to: &writer)
    }

    private static func renderMemberAccess(_ descriptor: MemberAccessDescriptor, to writer: inout LineWriter) {
        if let left = descriptor.left {
            render(left, to: &writer)
            writer.punctuation(.period)
        } else {
            writer.punctuation(.Prefix.period)
        }
        writer.token(SwiftIdentifier.sanitized(descriptor.right, position: .memberAccess))
    }

    private static func renderTuple(_ descriptor: TupleExpressionDescriptor, to writer: inout LineWriter) {
        writer.punctuation(.Prefix.leftParen)
        var iterator = descriptor.elements.makeIterator()
        if let first = iterator.next() {
            renderTupleElement(first, to: &writer)
            while let next = iterator.next() {
                writer.punctuation(.comma)
                renderTupleElement(next, to: &writer)
            }
        }
        writer.punctuation(.rightParen)
    }

    private static func renderTupleElement(_ descriptor: TupleExpressionDescriptor.TupleElement, to writer: inout LineWriter) {
        if let label = descriptor.label {
            writer.token(SwiftIdentifier.sanitized(label, position: .argumentLabel))
            writer.punctuation(.Postfix.colon)
        }
        render(descriptor.value, to: &writer)
    }

    private static func renderNilCoalescing(_ descriptor: NilCoalescingDescriptor, to writer: inout LineWriter) {
        render(descriptor.left, to: &writer)
        writer.punctuation(.Operator.nilCoalescing)
        render(descriptor.right, to: &writer)
    }

    private static func renderIfConditional(_ branches: [IfExpressionDescriptor.Branch], elseBody: ExpressionDescriptor? = nil, to writer: inout LineWriter) {
        // The whole chain is one logical line: each block's closing
        // brace is followed by the next `else` on the same physical line.
        var iterator = branches.makeIterator()
        if let first = iterator.next() {
            renderIfConditional(branch: first, to: &writer)
            while let next = iterator.next() {
                writer.token("else")
                renderIfConditional(branch: next, to: &writer)
            }
        }

        if let elseBody {
            writer.token("else")
            writer.block { writer in
                writer.writeLine { line in
                    render(elseBody, to: &line)
                }
            }
        }
    }

    private static func renderIfConditional(branch: IfExpressionDescriptor.Branch, to line: inout LineWriter) {
        line.token("if")
        render(branch.condition, to: &line)
        line.block { writer in
            writer.writeLine { line in
                render(branch.body, to: &line)
            }
        }
    }

    private static func renderTry(_ descriptor: TryDescriptor, to writer: inout LineWriter) {
        writer.token("try")
        switch descriptor.variant {
        case .none:
            break

        case .optional:
            writer.punctuation(.Postfix.questionMark)

        case .forced:
            writer.punctuation(.Postfix.exclamationMark)
        }
        render(descriptor.expression, to: &writer)
    }

    private static func renderAwait(_ expression: ExpressionDescriptor, to writer: inout LineWriter) {
        writer.token("await")
        render(expression, to: &writer)
    }

    private static func renderParenthesized(_ expression: ExpressionDescriptor, when needsGrouping: Bool, to writer: inout LineWriter) {
        guard needsGrouping else {
            return render(expression, to: &writer)
        }
        writer.punctuation(.Prefix.leftParen)
        render(expression, to: &writer)
        writer.punctuation(.rightParen)
    }

    private static func renderTypeCast(_ descriptor: TypeCastingOperatorDescriptor, to writer: inout LineWriter) {
        render(descriptor.expression, to: &writer)
        switch descriptor.kind {
        case .is:
            writer.token("is")
        case let .as(variant):
            writer.token("as")
            switch variant {
            case .none: break
            case .optionally:
                writer.punctuation(.Postfix.questionMark)
            case .forced:
                writer.punctuation(.Postfix.exclamationMark)
            }
        }
        writer.token(CodeRenderingSupport.renderedType(descriptor.type))
    }

    private static func renderPostfixSelf(_ descriptor: ExpressionDescriptor, to writer: inout LineWriter) {
        render(descriptor, to: &writer)
        writer.punctuation(.period)
        writer.token("self")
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
