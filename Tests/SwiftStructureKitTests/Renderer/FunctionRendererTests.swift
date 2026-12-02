//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct FunctionRendererTests {
    @Test("Render basic function without body")
    func renderBasicFunctionSignature() {
        let signature = FunctionSignatureDescriptor(
            name: "doSomething",
            parameters: [],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "func doSomething()\n")
    }

    @Test("Render generic parameters and where requirements")
    func renderGenericSignatures() {
        let unconstrained = FunctionSignatureDescriptor(
            name: "a1",
            genericParameters: ["T"],
            returns: .identifier("T"),
        )
        let constrained = FunctionSignatureDescriptor(
            name: "a2",
            genericParameters: [
                GenericParameterDescriptor("T", constraint: TypeComposition(.equatable))
            ],
            returns: .identifier("T"),
        )
        let qualifiedGenericArgument = FunctionSignatureDescriptor(
            name: "c2",
            parameters: [
                .init(
                    "j",
                    type: .generic("F", arguments: [.identifier("Int.Stride"), .identifier("T")])
                )
            ],
            genericParameters: ["T"],
            genericRequirements: [
                TypeConstraintDescriptor("T", conformsTo: .equatable)
            ]
        )

        let rendered = [unconstrained, constrained, qualifiedGenericArgument]
            .map { signature in
                RenderTest.render { writer in
                    FunctionRenderer.renderSignature(signature, to: &writer)
                }
            }
            .joined()

        expectRendered(rendered, equals: """
        func a1<T>() -> T
        func a2<T: Equatable>() -> T
        func c2<T>(j: F<Int.Stride, T>) where T: Equatable
        
        """)
    }

    @Test("Sanitize function and parameter identifiers")
    func sanitizeFunctionAndParameterIdentifiers() {
        let signature = FunctionSignatureDescriptor(
            comment: "Uses a sanitized parameter.",
            name: "default",
            parameters: [
                .init("1value", label: "try", type: .identifier("$Payload"), comment: "The payload."),
                .init("raw-value", label: "_", type: .string),
                .init("inout", type: .array(.int)),
            ],
            returns: .void,
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        /// Uses a sanitized parameter.
        ///
        /// - Parameters:
        ///   - _1value: The payload.
        ///   - raw_hyphen_value:
        ///   - inout:
        func `default`(try _1value: _dollar_Payload, _ raw_hyphen_value: String, `inout`: Array<Int>) -> ()
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render static public function with parameters and return type")
    func renderComplexFunctionSignature() {
        let signature = FunctionSignatureDescriptor(
            accessModifier: .public,
            isStatic: true,
            name: "calculate",
            parameters: [
                .init("key", label: "for", type: .string),
                .init("count", type: .int, defaultValue: .literal(.integer(10)))
            ],
            returns: .int,
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "public static func calculate(for key: String, count: Int = 10) -> Int\n")
    }

    @Test("Render result builders on functions and parameters")
    func renderResultBuildersOnFunctionAndParameters() {
        let signature = FunctionSignatureDescriptor(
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
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }

        expectRendered(output, equals: "@ViewBuilder @inlinable @discardableResult @_disfavoredOverload @available(iOS 17, *) public func render(@ViewBuilder content: () -> String)\n")
    }

    @Test func `render closure effects in function signatures`() {
        let signature = FunctionSignatureDescriptor(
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
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        func perform(completion: @MainActor @Sendable @escaping (Int) async throws(any Error) -> Void)
        
        """
        expectRendered(output, equals: expected)
    }

    @Test func `render inout parameters in function signatures`() {
        let signature = FunctionSignatureDescriptor(
            name: "perform",
            parameters: [
                .init("value", type: .identifier("SomeObj"), kind: .inout),
            ],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        func perform(value: inout SomeObj)

        """
        expectRendered(output, equals: expected)
    }

    @Test func `render variadic parameters in function signatures`() {
        let signature = FunctionSignatureDescriptor(
            name: "perform",
            parameters: [
                .init("value", type: .identifier("SomeObj"), kind: .variadic),
            ],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        func perform(value: SomeObj...)

        """
        expectRendered(output, equals: expected)
    }

    @Test func `render variadic parameters with following parameters function signatures`() {
        let signature = FunctionSignatureDescriptor(
            name: "perform",
            parameters: [
                .init("value", type: .identifier("SomeObj"), kind: .variadic),
                .init("base", type: .int),
            ],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        func perform(value: SomeObj..., base: Int)

        """
        expectRendered(output, equals: expected)
    }

    @Test("Render function with async and throwing effect specifiers")
    func renderFunctionWithEffects() {
        let signature = FunctionSignatureDescriptor(
            name: "fetchData",
            parameters: [],
            effects: EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws),
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        func fetchData() async throws(any Error)
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render function with rethrows effect specifier")
    func renderFunctionWithRethrows() {
        let signature = FunctionSignatureDescriptor(
            name: "performAction",
            parameters: [],
            effects: EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: false, throwingSpecifier: .rethrows),
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "func performAction() rethrows\n")
    }

    @Test("Render function with typed throws effect specifier")
    func renderFunctionWithTypedThrows() {
        let signature = FunctionSignatureDescriptor(
            name: "validate",
            parameters: [],
            effects: EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true, throwingSpecifier: .typed(.identifier("ValidationError")))
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "func validate() async throws(ValidationError)\n")
    }

    @Test("Render FunctionDescriptor with body and statements")
    func renderFunctionWithBody() {
        let function = FunctionDescriptor(
            signature: FunctionSignatureDescriptor(
                accessModifier: .internal,
                name: "greet",
                parameters: [.init("name", type: .string)],
                returns: .string,
            )
        ) {
            StatementDescriptor.return(.literal(.string("Hello!")))
        }
        let output = RenderTest.render { writer in
            FunctionRenderer.render(function, to: &writer)
        }
        let expected = """
        internal func greet(name: String) -> String {
            return "Hello!"
        }
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render DocComment with single parameter documentation")
    func renderDocCommentSingleParameter() {
        let signature = FunctionSignatureDescriptor(
            comment: "Performs process.",
            name: "process",
            parameters: [
                .init("input", type: .Foundation.data, comment: "The input data to process.")
            ],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        /// Performs process.
        ///
        /// - Parameter input: The input data to process.
        func process(input: Data)
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render DocComment with multiple parameter documentations")
    func renderDocCommentMultipleParameters() {
        let signature = FunctionSignatureDescriptor(
            comment: DocCommentDescriptor("Configures the item.\nAdditional details line."),
            name: "configure",
            parameters: [
                .init("name", label: "with", type: .string, comment: "The item name."),
                .init("count", type: .int, comment: "The total count.")
            ],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        let expected = """
        /// Configures the item.
        /// Additional details line.
        ///
        /// - Parameters:
        ///   - name: The item name.
        ///   - count: The total count.
        func configure(with name: String, count: Int)
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render parameter comments ignored if function doc comment is nil")
    func renderParameterCommentsIgnoredWithoutDocComment() {
        let signature = FunctionSignatureDescriptor(
            comment: nil,
            name: "run",
            parameters: [
                .init("step", type: .int, comment: "Step count")
            ],
        )
        let output = RenderTest.render { writer in
            FunctionRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "func run(step: Int)\n")
    }
}

@Suite(.tags(.renderer)) struct SubscriptRendererTests {
    @Test func renderSubscripts() {
        let descriptor = SubscriptSignatureDescriptor(
            parameters: [.init("index", label: "for", type: .int)],
            returns: .string,
        )

        let output = RenderTest.render { writer in
            SubscriptRenderer.renderSignature(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
        subscript(for index: Int) -> String { get }
        
        """)
    }

    @Test func renderStaticSubscripts() {
        let descriptor = SubscriptSignatureDescriptor(
            isStatic: true,
            parameters: [.init("index", type: .int)],
            returns: .identifier("Element"),
        )

        let output = RenderTest.render { writer in
            SubscriptRenderer.renderSignature(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
        static subscript(index: Int) -> Element { get }
        
        """)
    }

    @Test("Render subscript function")
    func renderSubscriptFunction() {
        let function = SubscriptDescriptor(
            signature: SubscriptSignatureDescriptor(
                parameters: [.init("index", label: "for", type: .int)],
                returns: .string,
            )) {
                StatementDescriptor.return(.raw("internal[index]"))
            }
        let output = RenderTest.render { writer in
            SubscriptRenderer.render(function, to: &writer)
        }
        let expected = """
        subscript(for index: Int) -> String {
            return internal[index]
        }
        
        """
        expectRendered(output, equals: expected)
    }
}
