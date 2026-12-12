//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct FunctionRendererTests {
    @Test func `render basic function without body content`() {
        let descriptor = FunctionDescriptor(
            name: "doSomething",
            parameters: [],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func doSomething() {}

            """)
    }

    @Test func `render unconstrained generic parameters`() {
        let descriptor = FunctionDescriptor(
            name: "writer",
            genericParameters: ["T"],
            returns: .identifier("T"),
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func writer<T>() -> T {}

            """)
    }

    @Test func `render constrained generic parameters`() {
        let descriptor = FunctionDescriptor(
            name: "writer",
            genericParameters: [
                GenericParameterDescriptor("T", constraint: TypeComposition(.equatable))
            ],
            returns: .identifier("T"),
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func writer<T: Equatable>() -> T {}

            """)
    }

    @Test func `render generic requirement`() {
        let descriptor = FunctionDescriptor(
            name: "writer",
            parameters: [
                .init(
                    "input",
                    type: .generic("Foo", arguments: [.identifier("Int.Stride"), .identifier("T")])
                )
            ],
            genericParameters: ["T"],
            genericRequirements: [
                TypeConstraintDescriptor("T", conformsTo: .equatable)
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func writer<T>(input: Foo<Int.Stride, T>) where T: Equatable {}

            """)
    }

    @Test func `sanitize function and parameter identifiers`() {
        let descriptor = FunctionDescriptor(
            comment: "Uses a sanitized parameter.",
            name: "default",
            parameters: [
                .init("1value", label: "try", type: .identifier("$Payload"), comment: "The payload."),
                .init("raw-value", label: "_", type: .string),
                .init("inout", type: .array(.int)),
            ],
            returns: .void,
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: RenderedExpectation("""
            /// Uses a sanitized parameter.
            ///
            /// - Parameters:
            ///   - _1value: The payload.
            ///   - raw_hyphen_value:
            ///   - inout:
            func `default`(try _1value: _dollar_Payload, _ raw_hyphen_value: String, `inout`: Array<Int>) -> () {}

            """))
    }

    @Test func `render static public function with parameters and return type`() {
        let descriptor = FunctionDescriptor(
            accessModifier: .public,
            isStatic: true,
            name: "calculate",
            parameters: [
                .init("key", label: "for", type: .string),
                .init("count", type: .int, defaultValue: .literal(.integer(10)))
            ],
            returns: .int,
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            public static func calculate(for key: String, count: Int = 10) -> Int {}

            """)
    }

    @Test func `render result builders on functions and parameters`() {
        let descriptor = FunctionDescriptor(
            attributes: [.resultBuilder("ViewBuilder"), .inlinable, .discardableResult, .disfavoredOverload, .available(.init(iOS: 17))],
            accessModifier: .public,
            name: "render",
            parameters: [
                .init(
                    "content",
                    type: .closure(parameters: [], returns: .string),
                    attributes: [.resultBuilder("@ViewBuilder")],
                )
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }

        expectRendered(output, equals: """
            @ViewBuilder @inlinable @discardableResult @_disfavoredOverload @available(iOS 17, *) public func render(@ViewBuilder content: () -> String) {}

            """)
    }

    @Test func `render closure effects in function signatures`() {
        let descriptor = FunctionDescriptor(
            name: "perform",
            parameters: [
                .init(
                    "completion",
                    type: .closure(
                        parameters: [.int],
                        returns: .identifier("Void"),
                        isEscaping: true,
                        attributes: [.mainActor, .init("Sendable")],
                        effects: EffectSpecifiers<ThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws)
                    ),
                ),
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func perform(completion: @MainActor @Sendable @escaping (Int) async throws(any Error) -> Void) {}

            """)
    }

    @Test func `render inout parameters in function`() {
        let descriptor = FunctionDescriptor(
            name: "perform",
            parameters: [
                .init("value", type: .identifier("SomeObj"), kind: .inout),
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func perform(value: inout SomeObj) {}

            """)
    }

    @Test func `render variadic parameters in function`() {
        let descriptor = FunctionDescriptor(
            name: "perform",
            parameters: [
                .init("value", type: .identifier("SomeObj"), kind: .variadic),
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func perform(value: SomeObj...) {}

            """)
    }

    @Test func `render variadic parameters with following parameters function`() {
        let descriptor = FunctionDescriptor(
            name: "perform",
            parameters: [
                .init("value", type: .identifier("SomeObj"), kind: .variadic),
                .init("base", type: .int),
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func perform(value: SomeObj..., base: Int) {}

            """)
    }

    @Test func `render function with async and throwing effect specifiers`() {
        let descriptor = FunctionDescriptor(
            name: "fetchData",
            parameters: [],
            effects: EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws),
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func fetchData() async throws(any Error) {}

            """)
    }

    @Test func `render function with rethrows effect specifier`() {
        let descriptor = FunctionDescriptor(
            name: "performAction",
            parameters: [],
            effects: EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: false, throwingSpecifier: .rethrows),
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func performAction() rethrows {}

            """)
    }

    @Test func `render function with typed throws effect specifier`() {
        let descriptor = FunctionDescriptor(
            name: "validate",
            parameters: [],
            effects: EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true, throwingSpecifier: .typed(.identifier("ValidationError")))
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func validate() async throws(ValidationError) {}

            """)
    }

    @Test func `render FunctionDescriptor with body and statements`() {
        let descriptor = FunctionDescriptor(
            accessModifier: .internal,
            name: "greet",
            parameters: [.init("name", type: .string)],
            returns: .string,
        ) {
            StatementDescriptor.return(.literal(.string("Hello!")))
        }
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            internal func greet(name: String) -> String {
                return "Hello!"
            }

            """)
    }

    @Test func `render DocComment with single parameter documentation`() {
        let descriptor = FunctionDescriptor(
            comment: "Performs process.",
            name: "process",
            parameters: [
                .init("input", type: .Foundation.data, comment: "The input data to process.")
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: RenderedExpectation("""
            /// Performs process.
            ///
            /// - Parameter input: The input data to process.
            func process(input: Data) {}

            """))
    }

    @Test func `render DocComment with multiple parameter documentations`() {
        let descriptor = FunctionDescriptor(
            comment: DocCommentDescriptor("Configures the item.\nAdditional details line."),
            name: "configure",
            parameters: [
                .init("name", label: "with", type: .string, comment: "The item name."),
                .init("count", type: .int, comment: "The total count.")
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: RenderedExpectation("""
            /// Configures the item.
            /// Additional details line.
            ///
            /// - Parameters:
            ///   - name: The item name.
            ///   - count: The total count.
            func configure(with name: String, count: Int) {}

            """))
    }

    @Test func `render parameter comments ignored if function doc comment is nil`() {
        let descriptor = FunctionDescriptor(
            comment: nil,
            name: "run",
            parameters: [
                .init("step", type: .int, comment: "Step count")
            ],
        ) {}
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            func run(step: Int) {}

            """)
    }
}
