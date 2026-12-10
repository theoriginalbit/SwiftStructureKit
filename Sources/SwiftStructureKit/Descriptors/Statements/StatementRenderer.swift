//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum StatementRenderer {
    static func render(_ statements: [StatementDescriptor], to writer: inout CodeWriter) {
        for statement in statements {
            render(statement, to: &writer)
        }
    }

    static func render(_ statement: StatementDescriptor, to writer: inout CodeWriter) {
        switch statement {
        case let .assignment(descriptor):
            renderAssignment(descriptor, to: &writer)

        case let .expression(expression):
            writer.writeLine { writer in ExpressionRenderer.render(expression, to: &writer) }

        case let .declaration(descriptor):
            renderDeclaration(descriptor, to: &writer)

        case let .property(descriptor):
            precondition(descriptor.accessModifier == nil, "Local properties cannot have access modifiers.")
            precondition(!descriptor.isStatic, "Local properties cannot be static.")
            PropertyRenderer.render(descriptor, to: &writer)

        case let .comment(descriptor):
            CommentRenderer.render(descriptor, to: &writer)

        case let .compilerControl(descriptor):
            CompilerControlRenderer.render(descriptor, to: &writer)

        case let .controlTransfer(descriptor):
            renderControlTransfer(descriptor, to: &writer)

        case let .conditional(descriptor):
            renderConditional(descriptor, to: &writer)

        case let .labeled(descriptor):
            renderLabeled(descriptor, to: &writer)

        case let .do(descriptor):
            renderDo(descriptor, to: &writer)
        }
    }

    private static func renderAssignment(_ descriptor: AssignmentStatementDescriptor, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            ExpressionRenderer.render(descriptor.left, to: &writer)
            writer.write(.assign)
            ExpressionRenderer.render(descriptor.right, to: &writer)
        }
    }

    private static func renderDeclaration(_ descriptor: DeclarationStatementDescriptor, to writer: inout CodeWriter) {
        PropertyRenderer.render(
            PropertyDescriptor(
                descriptor.identifier,
                type: descriptor.type,
                kind: .stored(descriptor.kind, defaultValue: descriptor.expression)
            ),
            to: &writer
        )
    }

    private static func renderControlTransfer(_ descriptor: ControlTransferDescriptor, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            switch descriptor {
            case let .return(expression):
                writer.write("return")
                if let expression {
                    ExpressionRenderer.render(expression, to: &writer)
                }
            case let .throw(expression):
                writer.write("throw")
                ExpressionRenderer.render(expression, to: &writer)
            case let .continue(label):
                writer.write("continue")
                if let label {
                    writer.write(label)
                }
            case let .break(label):
                writer.write("break")
                if let label {
                    writer.write(label)
                }
            case .fallthrough:
                writer.write("fallthrough")
            }
        }
    }

    private static func renderConditional(_ descriptor: ConditionalStatementDescriptor, to writer: inout CodeWriter) {
        switch descriptor {
        case let .if(descriptor):
            renderIfConditional(descriptor.branches, to: &writer)

        case let .ifElse(descriptor):
            renderIfConditional(descriptor.branches, elseBody: descriptor.elseBody, to: &writer)

        case let .guard(descriptor):
            writer.writeLine { writer in
                writer.write("guard")
                ExpressionRenderer.render(descriptor.condition, to: &writer)
                writer.write("else")
                writer.block(descriptor.elseBody)
            }
        }
    }

    private static func renderIfConditional(
        _ branches: [IfStatementDescriptor.Branch],
        elseBody: CodeBlockDescriptor? = nil,
        label: String? = nil,
        to writer: inout CodeWriter
    ) {
        // The whole chain is one logical line: each block's closing
        // brace is followed by the next `else` on the same physical line.
        writer.writeLine { writer in
            renderLabel(label, to: &writer)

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
                writer.block(elseBody)
            }
        }
    }

    private static func renderIfConditional(branch: IfStatementDescriptor.Branch, to writer: inout CodeWriter) {
        writer.write("if")
        ExpressionRenderer.render(branch.condition, to: &writer)
        writer.block(branch.body)
    }

    private static func renderLabeled(_ descriptor: LabeledStatementDescriptor, to writer: inout CodeWriter) {
        let label = SwiftIdentifier.sanitized(descriptor.label)
        switch descriptor.statement {
        case let .if(descriptor):
            renderIfConditional(descriptor.branches, label: label, to: &writer)

        case let .ifElse(descriptor):
            renderIfConditional(descriptor.branches, elseBody: descriptor.elseBody, label: label, to: &writer)

        case let .do(descriptor):
            renderDo(descriptor, label: label, to: &writer)
        }
    }

    private static func renderLabel(_ label: String?, to writer: inout CodeWriter) {
        if let label {
            writer.write(label)
            writer.write(.Postfix.colon)
        }
    }

    private static func renderDo(_ descriptor: DoStatementDescriptor, label: String? = nil, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            renderLabel(label, to: &writer)

            writer.write("do")
            writer.block(descriptor.body)
            if let catchBody = descriptor.catchBody {
                writer.write("catch")
                writer.block(catchBody)
            }
        }
    }
}
