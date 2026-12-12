//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct ProtocolRendererTests {
    @Test func `render empty protocol`() {
        let descriptor = ProtocolDescriptor("Marker") {}
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            protocol Marker {}

            """)
    }

    @Test func `sanitize protocol and property identifiers`() {
        let descriptor = ProtocolDescriptor("$Readable") {
            ProtocolPropertyDescriptor(
                comment: nil,
                identifier: "class",
                type: .identifier("$Value"),
                accessorSpecifier: .get,
            )
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            protocol _dollar_Readable {
                var `class`: _dollar_Value { get }
            }

            """)
    }

    @Test func `render protocol header and documentation comment`() {
        let descriptor = ProtocolDescriptor(
            "Sequence",
            comment: "A sequence of values.",
            accessModifier: .public,
            attributes: [.mainActor],
            genericParameters: ["Element"],
            conformances: [.sendable],
        ) {}
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            /// A sequence of values.
            @MainActor
            public protocol Sequence<Element>: Sendable {}

            """)
    }

    @Test func `render protocol associated types, properties, and function requirements`() throws {
        let descriptor = ProtocolDescriptor("Readable") {
            ProtocolAssociatedtypeDescriptor(
                "Content",
                conformsTo: .equatable,
                isPrimary: true,
            )
            ProtocolAssociatedtypeDescriptor(
                "Element",
                defaultType: .identifier("Content"),
            )
            ProtocolPropertyDescriptor(
                comment: "The current value.",
                identifier: "value",
                type: .identifier("Content"),
                accessorSpecifier: .get,
            )
            ProtocolPropertyDescriptor(
                comment: nil,
                identifier: "count",
                type: .int,
                accessorSpecifier: .getSet,
            )
            ProtocolPropertyDescriptor(
                comment: nil,
                identifier: "borrowedValue",
                type: .identifier("Content"),
                accessorSpecifier: .borrow,
            )
            ProtocolPropertyDescriptor(
                comment: nil,
                identifier: "mutableValue",
                type: .identifier("Content"),
                accessorSpecifier: .borrowMutate,
            )
            ProtocolMemberDescriptor.typealias(
                ProtocolTypealiasDescriptor("Alias", assignedType: .identifier("Content"))
            )
            FunctionDescriptor(
                comment: "Reads the next value.",
                name: "read",
                returns: .identifier("Content"),
            ) {}
            ProtocolSubscriptDescriptor(
                parameters: [.init("index", label: "at", type: .int)],
                returns: .identifier("Content"),
            )
            ProtocolInitializerDescriptor()
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Readable<Content> {
                associatedtype Content: Equatable

                associatedtype Element = Content

                /// The current value.
                var value: Content { get }

                var count: Int { get set }

                var borrowedValue: Content { borrow }

                var mutableValue: Content { borrow mutate }

                typealias Alias = Content

                /// Reads the next value.
                func read() -> Content

                subscript(at index: Int) -> Content { get }

                init()
            }

            """))
    }

    @Test func `render result builders on protocol properties and function parameters`() {
        let descriptor = ProtocolDescriptor("Renderable") {
            ProtocolPropertyDescriptor(
                comment: nil,
                attributes: [.resultBuilder("ViewBuilder")],
                identifier: "body",
                type: .identifier("Content"),
                accessorSpecifier: .get,
            )
            FunctionDescriptor(
                name: "render",
                parameters: [
                    .init("content", type: .identifier("Content"), attributes: [.resultBuilder("ViewBuilder")])
                ],
            ) {}
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Renderable {
                @ViewBuilder
                var body: Content { get }

                func render(@ViewBuilder content: Content)
            }

            """))
    }

    @Test func `function signatures are stripped of invalid mutators`() async {
        let descriptor = ProtocolDescriptor("Renderable") {
            FunctionDescriptor(
                accessModifier: .public,
                isStatic: true,
                name: "render",
                returns: .string,
            ) {}
            ActorFunctionDescriptor(
                accessModifier: .public,
                isNonisolated: true,
                isStatic: true,
                name: "prepare",
            ) {}
            ClassFunctionDescriptor(
                accessModifier: .open,
                isFinal: true,
                isOverride: true,
                staticModifier: .class,
                name: "finalise",
            ) {}
            ClassFunctionDescriptor(
                accessModifier: .open,
                isFinal: true,
                isOverride: true,
                staticModifier: .static,
                name: "finish",
            ) {}
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Renderable {
                static func render() -> String

                nonisolated static func prepare()

                static func finalise()

                static func finish()
            }

            """))
        await assertCompilation(output)
    }

    @Test(.isolatedSettings) func `function signatures are not stripped of invalid mutators when settings are disabled`() async {
        SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = false

        let descriptor = ProtocolDescriptor("Renderable") {
            FunctionDescriptor(
                accessModifier: .public,
                isStatic: true,
                name: "render",
                returns: .string,
            ) {}
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Renderable {
                public static func render() -> String
            }

            """))
        await assertCompilation(output, diagnostics: [
            DiagnosticSpec(line: 2, column: 5) {
                DiagnosticMessageSpec(severity: "error", message: "'public' modifier cannot be used in protocols")
                DiagnosticMessageSpec(severity: "note", message: "protocol requirements implicitly have the same access as the protocol itself")
            }
        ])
    }

    @Test(.isolatedSettings) func `actor function signatures are not stripped of invalid mutators when settings are disabled`() async {
        SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = false

        let descriptor = ProtocolDescriptor("Renderable") {
            ActorFunctionDescriptor(
                accessModifier: .public,
                isNonisolated: true,
                isStatic: true,
                name: "prepare",
            ) {}
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Renderable {
                public nonisolated static func prepare()
            }

            """))
        await assertCompilation(output, diagnostics: [
            DiagnosticSpec(line: 2, column: 5) {
                DiagnosticMessageSpec(severity: "error", message: "'public' modifier cannot be used in protocols")
                DiagnosticMessageSpec(severity: "note", message: "protocol requirements implicitly have the same access as the protocol itself")
            }
        ])
    }

    @Test(.isolatedSettings) func `class function signatures are not stripped of invalid mutators when settings are disabled`() async {
        SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = false

        let descriptor = ProtocolDescriptor("Renderable") {
            ClassFunctionDescriptor(
                accessModifier: .open,
                isFinal: true,
                isOverride: true,
                staticModifier: .class,
                name: "finalise",
            ) {}
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Renderable {
                open final override class func finalise()
            }

            """))
        await assertCompilation(output, diagnostics: [
            DiagnosticSpec(line: 2, column: 5) {
                DiagnosticMessageSpec(severity: "error", message: "'open' modifier cannot be used in protocols")
                DiagnosticMessageSpec(severity: "note", message: "protocol requirements implicitly have the same access as the protocol itself")
            },
            DiagnosticSpec(line: 2, column: 10, severity: "error", message: "static method cannot be declared both 'final' and 'open'"),
            DiagnosticSpec(line: 2, column: 31, severity: "error", message: "class methods are only allowed within classes; use 'static' to declare a requirement fulfilled by either a static or class method"),
            DiagnosticSpec(line: 2, column: 36, severity: "error", message: "method does not override any method from its parent protocol"),
        ])
    }

    @Test(.isolatedSettings) func `static class function signatures are not stripped of invalid mutators when settings are disabled`() async {
        SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = false

        let descriptor = ProtocolDescriptor("Renderable") {
            ClassFunctionDescriptor(
                accessModifier: .open,
                isFinal: true,
                isOverride: true,
                staticModifier: .static,
                name: "finish",
            ) {}
        }
        let output = RenderTest.render { writer in
            ProtocolRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: RenderedExpectation("""
            protocol Renderable {
                open final override static func finish()
            }

            """))
        await assertCompilation(output, diagnostics: [
            DiagnosticSpec(line: 2, column: 5) {
                DiagnosticMessageSpec(severity: "error", message: "'open' modifier cannot be used in protocols")
                DiagnosticMessageSpec(severity: "note", message: "protocol requirements implicitly have the same access as the protocol itself")
            },
            DiagnosticSpec(line: 2, column: 10, severity: "error", message: "static method cannot be declared both 'final' and 'open'"),
            DiagnosticSpec(line: 2, column: 37, severity: "error", message: "method does not override any method from its parent protocol"),
        ])
    }
}
