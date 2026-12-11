//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct StatementRendererTests {
    // MARK: - Assignment

    @Test func `var declaration`() {
        let input = StatementDescriptor.var("test", type: .optional(.string))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "var test: Optional<String>\n")
    }

    @Test func `var statement`() {
        let input = StatementDescriptor.var("test", type: .int, expression: .literal(.integer(123)))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "var test: Int = 123\n")
    }

    @Test func `let declaration`() {
        let input = StatementDescriptor.let("test", type: .optional(.string))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "let test: Optional<String>\n")
    }

    @Test func `let statement`() {
        let input = StatementDescriptor.let("test", type: .int, expression: .literal(.integer(123)))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "let test: Int = 123\n")
    }

    @Test func `assignment statement`() {
        let input = StatementDescriptor.assignment(
            .selfMember("name"),
            .identifier("name"),
        )
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: "self.name = name\n")
    }

    @Test func `assignment if expression`() {
        let input = StatementDescriptor.assignment(
            .memberAccess("self", "name"),
            .if(.memberAccess("name", "isEmpty"), .literal(.string("User")), else: .identifier("name")),
        )
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: """
            self.name = if name.isEmpty {
                "User"
            } else {
                name
            }

            """)
    }

    @Test func `assignment with function call expression`() {
        let input = StatementDescriptor.assignment(
            "self.descriptor",
            .functionCall(
                "TypealiasDescriptor",
                [
                    .init(value: .raw("name")),
                    .init(label: "attributes", value: .raw("attributes")),
                    .init(label: "assignedType", value: .raw("assignedType")),
                ],
            ),
        )
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: "self.descriptor = TypealiasDescriptor(name, attributes: attributes, assignedType: assignedType)\n")
    }

    @Test func `expression statement with nested function call`() {
        let block = CodeBlockDescriptor {
            ExpressionDescriptor.functionCall(
                "self.init",
                ArgumentsList {
                    Argument(value: .identifier("identifier"))
                    Argument(label: "comment", value: .raw("comment"))
                    Argument(label: "members", value: .functionCall("members"))
                }
            )
            StatementDescriptor.assignment(
                "self.kind",
                .functionCall(
                    "Kind.conformsTo",
                    ArgumentsList([
                        .init(
                            value: .functionCall(
                                "TypeComposition",
                                [.init(value: .raw("other"))],
                            ),
                        ),
                    ]),
                ),
            )
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            self.init(identifier, comment: comment, members: members())
            self.kind = Kind.conformsTo(TypeComposition(other))

            """)
    }

    @Test func `stored and computed properties`() {
        let statements = CodeBlockDescriptor {
            PropertyDescriptor.var(
                "stored",
                type: .int,
                defaultValue: .literal(.integer(1)),
            )
            PropertyDescriptor.computed("computed", type: .int) {
                StatementDescriptor.return(.literal(.integer(2)))
            }
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(statements.statements, to: &writer)
        }

        expectRendered(output, equals: """
            var stored: Int = 1
            var computed: Int {
                return 2
            }

            """)
    }

    @Test func `local property with access modifier exits`() async {
        await #expect(processExitsWith: .failure) {
            let property = PropertyDescriptor.var(
                "invalid",
                accessModifier: .private,
                type: .int,
            )
            var writer = CodeWriter(indentUsing: .spaces(4))
            StatementRenderer.render(.property(property), to: &writer)
        }
    }

    @Test func `local static property exits`() async {
        await #expect(processExitsWith: .failure) {
            let property = PropertyDescriptor.var(
                "invalid",
                isStatic: true,
                type: .int,
            )
            var writer = CodeWriter(indentUsing: .spaces(4))
            StatementRenderer.render(.property(property), to: &writer)
        }
    }

    // MARK: - Return

    @Test func `render just return`() {
        let input = StatementDescriptor.return()
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "return\n")
    }

    @Test func `render return with value`() {
        let input = StatementDescriptor.return(.literal(.integer(123)))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "return 123\n")
    }

    // MARK: - Conditional statements

    @Test func `if else if else`() {
        let block = CodeBlockDescriptor {
            StatementDescriptor.if(.raw("value > 0")) {
                StatementDescriptor.return(.literal(.integer(1)))
            }
            .elseIf(.raw("value < 0")) {
                StatementDescriptor.return(.literal(.integer(-1)))
            }
            .else {
                StatementDescriptor.return(.literal(.integer(0)))
            }
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            if value > 0 {
                return 1
            } else if value < 0 {
                return -1
            } else {
                return 0
            }

            """)
    }

    @Test func `if with else`() {
        let block = CodeBlockDescriptor {
            StatementDescriptor.if(.raw("isEnabled")) {
                StatementDescriptor.return()
            } else: {
                StatementDescriptor.expression(.functionCall("performWork"))
            }
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            if isEnabled {
                return
            } else {
                performWork()
            }

            """)
    }

    @Test func `if without else`() {
        let block = CodeBlockDescriptor {
            StatementDescriptor.if(.identifier("isEnabled")) {
                StatementDescriptor.return()
            }
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            if isEnabled {
                return
            }

            """)
    }

    @Test func `guard with continuation`() {
        let block = CodeBlockDescriptor {
            StatementDescriptor.guard(.identifier("isValid")) {
                StatementDescriptor.return()
            }
            StatementDescriptor.return(.raw("value"))
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            guard isValid else {
                return
            }
            return value

            """)
    }

    // MARK: - Labeled statements

    @Test func `labeled if`() {
        let block = CodeBlockDescriptor {
            StatementDescriptor.if(.identifier("isEnabled")) {
                StatementDescriptor.return()
            }
            .labeled("outer")
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            outer: if isEnabled {
                return
            }

            """)
    }

    @Test func `labeled if else if else`() {
        let block = CodeBlockDescriptor {
            StatementDescriptor.if(.raw("value > 0")) {
                StatementDescriptor.return(.literal(.integer(1)))
            }
            .elseIf(.raw("value < 0")) {
                StatementDescriptor.return(.literal(.integer(-1)))
            }
            .else {
                StatementDescriptor.return(.literal(.integer(0)))
            }
            .labeled("check")
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(block.statements, to: &writer)
        }

        expectRendered(output, equals: """
            check: if value > 0 {
                return 1
            } else if value < 0 {
                return -1
            } else {
                return 0
            }

            """)
    }

    @Test func `labeled do`() {
        let input = StatementDescriptor.labeled("outer", .do {
            StatementDescriptor.if(.functionCall("doTheThing")) {
                .break("outer")
            }
        })
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: """
            outer: do {
                if doTheThing() {
                    break outer
                }
            }

            """)
    }

    @Test func `labeled do with catch`() {
        let input = StatementDescriptor.labeled("outer", .do {
            StatementDescriptor.try(.functionCall("doTheThing"))
        } catch: {
            StatementDescriptor.try(.functionCall("attemptRecovery"))
            StatementDescriptor.continue("outer")
        })
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: """
            outer: do {
                try doTheThing()
            } catch {
                try attemptRecovery()
                continue outer
            }

            """)
    }

    // MARK: - Do/catch statement

    @Test func `do without catch`() {
        let input = StatementDescriptor.do {
            StatementDescriptor.functionCall("doTheThing")
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: """
            do {
                doTheThing()
            }

            """)
    }

    @Test func `do with catch`() {
        let input = StatementDescriptor.do {
            StatementDescriptor.try(.functionCall("doTheThing"))
        } catch: {
            StatementDescriptor.functionCall("doTheFallbackThing")
        }
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: """
            do {
                try doTheThing()
            } catch {
                doTheFallbackThing()
            }

            """)
    }

    // MARK: - Compiler directives

    @Test func `render warning diagnostic directive`() {
        let descriptor = DiagnosticDirectiveDescriptor.warning("This is my warning")
        let output = RenderTest.render { writer in
            StatementRenderer.render(.compilerControl(.directive(descriptor)), to: &writer)
        }
        expectRendered(output, equals: """
            #warning("This is my warning")

            """)
    }

    @Test func `render error diagnostic directive`() {
        let descriptor = DiagnosticDirectiveDescriptor.error("This is an error")
        let output = RenderTest.render { writer in
            StatementRenderer.render(.compilerControl(.directive(descriptor)), to: &writer)
        }
        expectRendered(output, equals: """
            #error("This is an error")

            """)
    }

    @Test func `render compiler conditional`() {
        let descriptor = StatementDescriptor.compilerControl(.conditional(
            .if(.raw("DEBUG")) {
                FunctionCallDescriptor(calledIdentifier: "doDebugThing")
            } else: {
                FunctionCallDescriptor(calledIdentifier: "doReleaseThing")
            }))
        let output = RenderTest.render { writer in
            StatementRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: """
            #if DEBUG
            doDebugThing()
            #else
            doReleaseThing()
            #endif

            """)
    }

    @Test func `rendered compiler conditional de-indents`() {
        typealias TLD = TopLevelDeclarationDescriptor
        typealias Decl = DeclarationDescriptor
        typealias Stmt = StatementDescriptor

        let file = SwiftFile {
            TLD.struct("Worker") {
                FunctionDescriptor(name: "performWork") {
                    Stmt.compilerControl(.conditional(
                        .if(.raw("DEBUG")) {
                            FunctionCallDescriptor(calledIdentifier: "doDebugThing")
                        } else: {
                            FunctionCallDescriptor(calledIdentifier: "doReleaseThing")
                        }))
                }
            }
        }
        let output = String(decoding: file.render(), as: UTF8.self)
        expectRendered(output, equals: """
            struct Worker {
                func performWork() {
            #if DEBUG
                    doDebugThing()
            #else
                    doReleaseThing()
            #endif
                }
            }

            """)
    }
}
