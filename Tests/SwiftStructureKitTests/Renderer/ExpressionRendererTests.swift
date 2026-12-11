//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct ExpressionRendererTests {
    @Test func `if else expression`() {
        let input = ExpressionDescriptor.if(
            .raw("value > 0"),
            .literal(.integer(1))
        ).elseIf(
            .raw("value < 0"),
            body: .literal(.integer(-1))
        ).else(
            body: .literal(.integer(0))
        )
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(.ifElse(input), to: &writer)
        }

        expectRendered(output, equals: """
        if value > 0 {
        	1
        } else if value < 0 {
        	-1
        } else {
        	0
        }
        """)
    }

    @Test func `if expression uses configured indentation`() {

        let input = ExpressionDescriptor.if(
            .identifier("isEnabled"),
            .literal(.integer(1)),
            else: .literal(.integer(2)),
        )
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }

        expectRendered(output, equals: """
        if isEnabled {
        	1
        } else {
        	2
        }
        """)
    }

    @Test func `composing try await with control transfer`() {
        let input = StatementDescriptor.return(
            .try(.await(.functionCall("fn")))
        )
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: """
            return try await fn()

            """)
    }

    @Test func `optional try`() {
        let input = StatementDescriptor.optionalTry(.functionCall("fn"))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: """
            try? fn()

            """)
    }

    @Test func `forced try`() {
        let input = StatementDescriptor.forcedTry(.functionCall("fn"))
        let output = RenderTest.render { writer in
            StatementRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: """
            try! fn()

            """)
    }

    @Test func `in out`() {
        let input = ExpressionDescriptor.inOut(.identifier("writer"))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "&writer")
    }

    @Test func `forced value`() {
        let input = ExpressionDescriptor.memberAccess(
            .forcedValue(.identifier("provider")),
            "value"
        )
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "provider!.value")
    }

    @Test func `optional chaining`() {
        let input = ExpressionDescriptor.memberAccess(
            .optionalChaining(.identifier("provider")),
            "value"
        )
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "provider?.value")
    }

    @Test func `optional chaining invokes an optional closure`() {
        let input = ExpressionDescriptor.functionCall(.optionalChaining(.identifier("completionHandler")))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "completionHandler?()")
    }

    static let nilCoalescingArguments = [
        (.nilCoalescing("a", "b"), "a ?? b"),
        (.nilCoalescing(.nilCoalescing("a", "b"), "c"), "a ?? b ?? c"),
        (.nilCoalescing("a", .nilCoalescing("b", "c")), "a ?? b ?? c"),
        (.memberAccess(.parenthesized(.nilCoalescing("a", .literal(.integer(6)))), "value"), "(a ?? 6).value"),
        (
            .memberAccess(.parenthesized(.optionalTry(.nilCoalescing("v", .literal(.integer(6))))), "hashValue"),
            "(try? v ?? 6).hashValue"
        ),
    ] as [(ExpressionDescriptor, String)]

    @Test(arguments: Self.nilCoalescingArguments) func `nil coalescing`(input: ExpressionDescriptor, expected: String) {
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: expected)
    }

    @Test func `tuple`() {
        let input = ExpressionDescriptor.tuple(TupleExpressionDescriptor(
            ExpressionDescriptor.literal("1"),
            ExpressionDescriptor.literal(2),
            ExpressionDescriptor.literal(3),
            TupleExpressionDescriptor.TupleElement(label: "foo", .literal("bar")),
            TupleExpressionDescriptor.TupleElement(.literal(true)),
        ))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: """
        ("1", 2, 3, foo: "bar", true)
        """)
    }

    @Test func `member access`() {
        let input = ExpressionDescriptor.memberAccess(.identifier("service"), "send")
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "service.send")
    }

    @Test func `self member access`() {
        let input = ExpressionDescriptor.memberAccess(.selfMember("foo"))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "self.foo")
    }

    @Test func `super member access`() {
        let input = ExpressionDescriptor.memberAccess(.superMember("foo"))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "super.foo")
    }

    @Test func `type casting is`() {
        let input = ExpressionDescriptor.identifier("name").is("String")
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "name is String")
    }

    @Test func `type casting as`() {
        let input = ExpressionDescriptor.identifier("name").as("NameProtocol")
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "name as NameProtocol")
    }

    @Test func `type casting as optionally`() {
        let input = ExpressionDescriptor.identifier("object").as("ToyProtocol", .optionally)
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "object as? ToyProtocol")
    }

    @Test func `type casting as forced`() {
        let input = ExpressionDescriptor.identifier("pet").as("HeadOfHousehold", .forced)
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "pet as! HeadOfHousehold")
    }

    @Test func `postfix self with type identifier`() {
        let input = ExpressionDescriptor.postfixSelf(.identifier("Foo"))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "Foo.self")
    }

    @Test func `postfix self with variable identifier`() {
        let input = ExpressionDescriptor.postfixSelf(.identifier("bar"))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "bar.self")
    }

    @Test func `postfix self with arbitrary expression`() {
        let input = ExpressionDescriptor.postfixSelf(.parenthesized(
            .await(.functionCall(.identifier("fizzBuzz")))
        ))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "(await fizzBuzz()).self")
    }

    @Test func `subscript`() {
        let input = ExpressionDescriptor.subscript(.init(calledIdentifier: "dict", arguments: ArgumentsList {
            Argument(value: .literal(0))
            Argument(label: "default", value: .literal(10))
        }))
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(input, to: &writer)
        }
        expectRendered(output, equals: "dict[0, default: 10]")
    }

    @Test func `function call of member access`() {
        let input = FunctionCallDescriptor(
            calledExpression: .memberAccess(.identifier("service"), "send"),
            arguments: [ExpressionDescriptor.literal(1)]
        )
        let output = RenderTest.renderLine { writer in
            ExpressionRenderer.render(.functionCall(input), to: &writer)
        }
        expectRendered(output, equals: "service.send(1)")
    }
}
