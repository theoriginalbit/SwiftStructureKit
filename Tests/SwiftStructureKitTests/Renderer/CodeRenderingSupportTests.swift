//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct CodeRenderingSupportTests {
    static let renderAccessModifiersArguments = [
        (.public, "public"),
        (.package, "package"),
        (.internal, "internal"),
        (.fileprivate, "fileprivate"),
        (.private, "private"),
    ] as [(AccessModifierDescriptor, String)]

    @Test(arguments: Self.renderAccessModifiersArguments) func `render every access modifier`(modifier: AccessModifierDescriptor, expected: String) {
        let output = RenderTest.render { writer in
            if let mutator = _AccessModifierMutator(modifier) {
                mutator.write(to: &writer)
            }
        }
        #expect(output == expected)
    }

    static let renderAttributesArguments = [
        (AttributeDescriptor("Observable"), "@Observable"),
        (AttributeDescriptor("@Observable"), "@Observable"),
        (.resultBuilder("ViewBuilder"), "@ViewBuilder"),
        (.available("iOS 17, *"), "@available(iOS 17, *)"),
        (.available(.init(iOS: 17)), "@available(iOS 17, *)"),
        (.available(.init(iOS: 17.0)), "@available(iOS 17.0, *)"),
        // using platformVersion directly does not include the wildcard
        (.available(.platformVersion(platformName: .iOS, version: 17)), "@available(iOS 17)"),
        (.available(.wildcard, .unavailable), "@available(*, unavailable)"),
        (.available(.wildcard, .unavailable, .message("Not available")), "@available(*, unavailable, message: \"Not available\")"),
        (.objc(), "@objc"),
        (.objc("SKValue"), "@objc(SKValue)"),
        (.mainActor, "@MainActor"),
        (.frozen, "@frozen"),
        (.inlinable, "@inlinable"),
        (.discardableResult, "@discardableResult"),
        (.disfavoredOverload, "@_disfavoredOverload"),
    ]

    @Test(arguments: Self.renderAttributesArguments) func `render every attribute kind`(attribute: AttributeDescriptor, expected: String) {
        let result = RenderTest.renderLine { writer in
            AttributeRenderer.render(attribute, to: &writer)
        }
        #expect(result == expected)
    }

    private static let typeReferences: [(TypeReference, String)] = [
        (.array(.identifier("Element")), "Array<Element>"), (.any(.sendable), "any Sendable"),
        (.dictionary(key: .string, value: .optional(.int)), "Dictionary<String, Optional<Int>>"),
        (.some(.identifier("Sequence")), "some Sequence"), (.identifier("Foo.Bar"), "Foo.Bar"),
        (.tuple {
            TupleElementDescriptor(label: "name", type: .string)
            TupleElementDescriptor(type: .int)
        }, "(name: String, Int)"), (.tuple(.int, .string), "(Int, String)"),
        (.closure(parameters: [.int, .string], returns: .bool), "(Int, String) -> Bool"),
        (.generic("F", arguments: [.int, .identifier("Int.Stride")]), "F<Int, Int.Stride>"),
        (.string.typeMetatype, "String.Type"), (.identifier("Foo").protocolMetatype, "Foo.Protocol"),
        (.metatype(.type(.array(.int))), "Array<Int>.Type"),

        // builtins
        (.error, "Error"), (.string, "String"), (.int, "Int"), (.int8, "Int8"), (.int16, "Int16"),
        (.int32, "Int32"), (.int64, "Int64"), (.int128, "Int128"), (.uint, "UInt"), (.uint8, "UInt8"),
        (.uint16, "UInt16"), (.uint32, "UInt32"), (.uint64, "UInt64"), (.uint128, "UInt128"),
        (.double, "Double"), (.float, "Float"), (.float16, "Float16"), (.float32, "Float32"),
        (.float64, "Float64"), (.bool, "Bool"), (.sendable, "Sendable"), (.equatable, "Equatable"),
        (.hashable, "Hashable"), (.nonCopyable, "~Copyable"), (.void, "()"), (.anyType, "Any"), (.selfType, "Self"),
        (.Foundation.localizedError, "LocalizedError"), (.Foundation.data, "Data"), (.Foundation.date, "Date"),
        (.Foundation.url, "URL"), (.Foundation.timeInterval, "TimeInterval"),
    ]
    @Test(arguments: Self.typeReferences) func `type references render as expected`(input: TypeReference, expected: String) {
        let output = CodeRenderingSupport.renderedType(input)
        expectRendered(output, equals: expected)
    }

    @Test func `sanitize identifiers in rendered types and tuple labels`() {
        let output = CodeRenderingSupport.renderedTypesList([
            .identifier("$Response"),
            .tuple([TupleElementDescriptor(label: "try", type: .identifier("Value"))]),
        ])

        expectRendered(output, equals: "_dollar_Response, (try: Value)")
    }

    static let qualifiedIdentifierEscapingArguments = [
        ((TypeIdentifier("Color.default"), "Color.default")),
        (TypeIdentifier("self.init"), "self.init"),
        (TypeIdentifier("default.value"), "`default`.value"),
        (TypeIdentifier("self.$binding"), "self.$binding"),
        (TypeIdentifier("$binding.wrappedValue"), "$binding.wrappedValue"),
    ] as [(TypeIdentifier, String)]

    @Test(arguments: Self.qualifiedIdentifierEscapingArguments) func `qualified identifiers only escape the leading component`(identifier: TypeIdentifier, expected: String) {
        #expect(CodeRenderingSupport.renderedIdentifier(identifier) == expected)
    }

    @Test func `type names never carry a $ prefix even where expressions may`() {
        #expect(CodeRenderingSupport.renderedIdentifier(TypeIdentifier("$Response"), as: .type) == "_dollar_Response")
        #expect(CodeRenderingSupport.renderedIdentifier(TypeIdentifier("Outer.$Inner"), as: .type) == "Outer._dollar_Inner")
        #expect(CodeRenderingSupport.renderedType(.generic("$Box", arguments: [.int])) == "_dollar_Box<Int>")
    }

    @Test func `render generic parameters and where constraints separately`() {
        let parameter = GenericParameterDescriptor(
            "Element",
            constraint: TypeComposition([.equatable, .sendable])
        )
        let requirement = TypeConstraintDescriptor(
            "T",
            conformsTo: .equatable
        )

        #expect(CodeRenderingSupport.renderedGenericParameter(parameter) == "Element: Equatable & Sendable")
        #expect(CodeRenderingSupport.renderedConstraint(requirement) == "T: Equatable")
    }

    static let renderClosureArguments = [
        ([], EffectSpecifiers<ThrowingSpecifier>.none, "(Int) -> Void"),
        ([.init("Sendable")], EffectSpecifiers<ThrowingSpecifier>.none, "@Sendable (Int) -> Void"),
        ([.mainActor, .init("Sendable")], EffectSpecifiers<ThrowingSpecifier>.none, "@MainActor @Sendable (Int) -> Void"),
        ([.init("Sendable")], .async, "@Sendable (Int) async -> Void"),
        ([.init("Sendable")], .throws, "@Sendable (Int) throws(any Error) -> Void"),
        ([.init("Sendable")], .throws(.identifier("ReadError")), "@Sendable (Int) throws(ReadError) -> Void"),
        ([.init("Sendable")], EffectSpecifiers<ThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws), "@Sendable (Int) async throws(any Error) -> Void"),
    ] as [([AttributeDescriptor], EffectSpecifiers<ThrowingSpecifier>, String)]

    @Test(arguments: Self.renderClosureArguments) func `render closure attributes and effects`(
        attributes: [AttributeDescriptor],
        effects: EffectSpecifiers<ThrowingSpecifier>,
        expected: String
    ) {
        let closure = TypeReference.closure(
            parameters: [.int],
            returns: .identifier("Void"),
            attributes: attributes,
            effects: effects
        )

        #expect(CodeRenderingSupport.renderedType(closure) == expected)
    }

    static let namedConstantsArguments = [
        (Double.infinity, "Double.infinity"),
        (-Double.infinity, "-Double.infinity"),
        (Double.pi, "Double.pi"),
        (-Double.pi, "-Double.pi"),
        (Double.zero, "Double.zero"),
        (-Double.zero, "-Double.zero"),
        (Double.ulpOfOne, "Double.ulpOfOne"),
        (Double.greatestFiniteMagnitude, "Double.greatestFiniteMagnitude"),
        (-Double.greatestFiniteMagnitude, "-Double.greatestFiniteMagnitude"),
        (Double.leastNonzeroMagnitude, "Double.leastNonzeroMagnitude"),
        (Double.leastNormalMagnitude, "Double.leastNormalMagnitude"),
    ]

    @Test(arguments: Self.namedConstantsArguments) func `named constants`(value: Double, expected: String) {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        #expect(result == expected)
    }

    @Test func `Double.nan renders as Double.nan instead of literal value`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(.nan), into: &writer)
        }
        #expect(result == "Double.nan")
    }

    @Test func `Double.signalingNaN renders as Double.signalingNaN instead of literal value`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(.signalingNaN), into: &writer)
        }
        #expect(result == "Double.signalingNaN")
    }

    @Test func `negative nan has no sign`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(-Double.nan), into: &writer)
        }
        #expect(result == "Double.nan")
    }

    @Test(arguments: [1.0, -1.0, 1.5, -1.5, 0.1, 1e-5, 1e300, -1e300, 123456789.123456789]) func `ordinary values round trip`(value: Double) throws {
        let output = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        #expect(!output.hasPrefix("--"))
        let parsed = try #require(Double(output))
        #expect(parsed == value)
    }

    @Test(arguments: [0.5, 2.0, 1e-5]) func `negative has exactly one minus`(value: Double) {
        let pos = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(-value), into: &writer)
        }
        #expect(result == "-" + pos)
    }

    @Test(arguments: [.nan, .infinity, -.infinity, 0, -0.0, 42]) func `output is always non empty`(value: Double) {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        #expect(result.isEmpty == false)
    }

    @Test func `decimal integer literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.decimal(1234)), into: &writer)
        }
        #expect(result == "1234")
    }

    @Test func `hexadecimal integer literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.hexadecimal(0x4096Ee)), into: &writer)
        }
        #expect(result == "0x4096ee")
    }

    @Test func `binary integer literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.binary(0b100)), into: &writer)
        }
        #expect(result == "0b100")
    }

    @Test func `octal integer literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.octal(0o12345)), into: &writer)
        }
        #expect(result == "0o12345")
    }

    @Test func `render empty array literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.array([]), into: &writer)
        }
        #expect(result == "[]")
    }

    @Test func `render array literal`() {
        func int(_ value: Int) -> ExpressionDescriptor {
            .literal(.integer(.decimal(value)))
        }
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.array([
                int(1),
                int(2),
            ]), into: &writer)
        }
        let expected = """
        [
        	1,
        	2,
        ]
        """
        #expect(result == expected)
    }

    @Test func `render empty dictionary literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.dictionary([]), into: &writer)
        }
        #expect(result == "[:]")
    }

    @Test func `render dictionary literal`() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.dictionary([
                .init(key: .literal(.string("foo")), value: .literal(.integer(1))),
                .init(key: .literal(.string("bar")), value: .literal(.integer(2))),
            ]), into: &writer)
        }
        let expected = """
        [
        	"foo": 1,
        	"bar": 2,
        ]
        """
        #expect(result == expected)
    }
}
