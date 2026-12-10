//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct EnumRendererTests {
    @Test("Render uninhabited enum")
    func renderUninhabitedEnum() {
        let enumDescriptor = PlainEnumDescriptor("Direction")

        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            enum Direction {}

            """
        expectRendered(output, equals: expected)
    }

    @Test("Sanitize enum, case, and associated value identifiers")
    func sanitizeEnumIdentifiers() {
        let descriptor = AssociatedValueEnumDescriptor("$Response") {
            AssociatedValueEnumCaseDescriptor(
                "class",
                associatedValues: [
                    .init(label: "1-value", type: .identifier("try")),
                    .init(label: "_", type: .string),
                ]
            )
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(descriptor.descriptor, to: &writer)
        }
        let expected = """
            enum _dollar_Response {
                case `class`(_1_hyphen_value: `try`, _: String)
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render complex enum header with access modifier, generic types, and conformances")
    func renderComplexEnumHeader() {
        let enumDescriptor = PlainEnumDescriptor(
            "Result",
            accessModifier: .public,
            attributes: [.frozen, .objc("SKResult")],
            genericParameters: ["Success", "Failure"],
            conformances: [.sendable],
        )
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            @frozen
            @objc(SKResult)
            public enum Result<Success, Failure>: Sendable {}

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render plain enum with cases and doc comments")
    func renderPlainEnumWithCases() {
        let enumDescriptor = PlainEnumDescriptor(
            "CompassDirection",
            comment: "A compass direction.",
        ) {
            PlainEnumCaseDescriptor("north")
            PlainEnumCaseDescriptor("south", comment: "Heading south.")
            PlainEnumCaseDescriptor("east")
            PlainEnumCaseDescriptor("west")
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            /// A compass direction.
            enum CompassDirection {
                case north

                /// Heading south.
                case south

                case east
                case west
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render raw value enum with explicit and implicit raw values")
    func renderRawValueEnum() {
        let enumDescriptor = RawValueEnumDescriptor<String>(
            "HTTPMethod",
            accessModifier: .public,
            conformances: [.string]
        ) {
            RawValueEnumCaseDescriptor("get", rawValue: "GET")
            RawValueEnumCaseDescriptor("post", rawValue: .string("POST"))
            RawValueEnumCaseDescriptor("custom")
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            public enum HTTPMethod: String {
                case get = "GET"
                case post = "POST"
                case custom
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render raw value enum with integer raw values")
    func renderIntegerRawValueEnum() {
        let enumDescriptor = RawValueEnumDescriptor(
            "StatusCode",
            conformances: [.int]
        ) {
            RawValueEnumCaseDescriptor("ok", rawValue: 200)
            RawValueEnumCaseDescriptor("notFound", rawValue: .integer(404))
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            enum StatusCode: Int {
                case ok = 200
                case notFound = 404
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render associated value enum with labeled and unlabelled values")
    func renderAssociatedValueEnum() {
        let enumDescriptor = AssociatedValueEnumDescriptor("NetworkState") {
            "idle"
            AssociatedValueEnumCaseDescriptor(
                "loading",
                associatedValues: [.init(label: "progress", type: .double)]
            )
            AssociatedValueEnumCaseDescriptor(
                "success",
                associatedValues: [.init(label: "data", type: .identifier("Data")), .init(type: .string)]
            )
            AssociatedValueEnumCaseDescriptor(
                "failure",
                associatedValues: [.init(type: .identifier("Error"))]
            )
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            enum NetworkState {
                case idle
                case loading(progress: Double)
                case success(data: Data, String)
                case failure(Error)
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render enum with cases and members")
    func renderEnumWithCasesAndMembers() {
        let enumDescriptor = PlainEnumDescriptor(
            "State",
            accessModifier: .public,
            cases: {
                PlainEnumCaseDescriptor("active")
                PlainEnumCaseDescriptor("inactive")
            },
            members: {
                FunctionDescriptor(
                    accessModifier: .public,
                    name: "toggle",
                    returns: .identifier("State")
                ) {
                    StatementDescriptor.return(.raw("self == .active ? .inactive : .active"))
                }
            }
        )
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            public enum State {
                case active
                case inactive

                public func toggle() -> State {
                    return self == .active ? .inactive : .active
                }
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render associated value enum with labeled and unlabelled values")
    func renderAssociatedValueEnumWithDefaultValues() {
        let enumDescriptor = AssociatedValueEnumDescriptor("NetworkResult") {
            AssociatedValueEnumCaseDescriptor(
                "success",
                associatedValues: [
                    EnumCaseAssociatedValueDescriptor(type: .Foundation.data),
                    EnumCaseAssociatedValueDescriptor(type: .string, defaultValue: .literal(.string(""))),
                ],
            )
            AssociatedValueEnumCaseDescriptor(
                "failure",
                associatedValues: [
                    EnumCaseAssociatedValueDescriptor(
                        label: "afterAttempts",
                        type: .int,
                        defaultValue: .literal(.integer(1)),
                    ),
                    EnumCaseAssociatedValueDescriptor(
                        type: .optional(.identifier("Error")),
                        defaultValue: .literal(.nil)
                    )
                ],
            )
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = """
            enum NetworkResult {
                case success(Data, String = "")
                case failure(afterAttempts: Int = 1, Optional<Error> = nil)
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render namespace enum") func renderNamespaceEnum() throws {
        let enumDescriptor = PlainEnumDescriptor("L10n") {} members: {
            DeclarationDescriptor.mark("Screen-based localization")

            DeclarationDescriptor.enum("Screen") {} members: {
                FunctionDescriptor(
                    isStatic: true,
                    name: "okay",
                    returns: .string,
                ) {
                    StatementDescriptor.return(.literal(.string("Okay")))
                }
            }

            DeclarationDescriptor.mark("Ran out of ideas", separator: .above)

            DeclarationDescriptor.struct("Foo") {
                DeclarationDescriptor.todo("Add fizz buzz", separator: .aboveAndBelow)
                FunctionDescriptor(
                    name: "bar",
                    returns: .string,
                ) {
                    InlineCommentDescriptor("The first thing\nyou'll ever write")
                    StatementDescriptor.return(.literal(.string("Hello, world!")))
                }
            }

            DeclarationDescriptor.enum("CodingKeys") {
                "key"
                RawValueEnumCaseDescriptor("localizationValue", rawValue: "loc_value")
            }
        }
        let output = RenderTest.render { writer in
            EnumRenderer.render(enumDescriptor.descriptor, to: &writer)
        }
        let expected = RenderedExpectation("""
            enum L10n {
                // MARK: Screen-based localization

                enum Screen {
                    static func okay() -> String {
                        return "Okay"
                    }
                }

                // MARK: - Ran out of ideas

                struct Foo {
                    // TODO: - Add fizz buzz -

                    func bar() -> String {
                        // The first thing
                        // you'll ever write
                        return "Hello, world!"
                    }
                }

                enum CodingKeys: String {
                    case key
                    case localizationValue = "loc_value"
                }
            }

            """)
        expectRendered(output, equals: expected)
    }
}
