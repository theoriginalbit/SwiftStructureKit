//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct CodeRenderingSupportTests {
    @Test("Render every access modifier", arguments: [
        (.public, "public"),
        (.package, "package"),
        (.internal, "internal"),
        (.fileprivate, "fileprivate"),
        (.private, "private"),
    ] as [(AccessModifierDescriptor, String)])
    func renderAccessModifiers(modifier: AccessModifierDescriptor, expected: String) {
        #expect(CodeRenderingSupport.renderedAccessModifier(modifier) == expected)
    }

    @Test("Render every attribute kind", arguments: [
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
    ])
    func renderAttributes(attribute: AttributeDescriptor, expected: String) {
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

    @Test("Sanitize identifiers in rendered types and tuple labels")
    func sanitizeRenderedTypes() {
        let output = CodeRenderingSupport.renderedTypesList([
            .identifier("$Response"),
            .tuple([TupleElementDescriptor(label: "try", type: .identifier("Value"))]),
        ])

        expectRendered(output, equals: "_dollar_Response, (try: Value)")
    }

    @Test("Qualified identifiers only escape the leading component", arguments: [
        ((TypeIdentifier("Color.default"), "Color.default")),
        (TypeIdentifier("self.init"), "self.init"),
        (TypeIdentifier("default.value"), "`default`.value"),
        (TypeIdentifier("self.$binding"), "self.$binding"),
        (TypeIdentifier("$binding.wrappedValue"), "$binding.wrappedValue"),
    ] as [(TypeIdentifier, String)])
    func qualifiedIdentifierEscaping(identifier: TypeIdentifier, expected: String) {
        #expect(CodeRenderingSupport.renderedIdentifier(identifier) == expected)
    }

    @Test("Type names never carry a $ prefix even where expressions may")
    func typeIdentifiersRejectDollarPrefix() {
        #expect(CodeRenderingSupport.renderedIdentifier(TypeIdentifier("$Response"), as: .type) == "_dollar_Response")
        #expect(CodeRenderingSupport.renderedIdentifier(TypeIdentifier("Outer.$Inner"), as: .type) == "Outer._dollar_Inner")
        #expect(CodeRenderingSupport.renderedType(.generic("$Box", arguments: [.int])) == "_dollar_Box<Int>")
    }

    @Test("Render generic parameters and where constraints separately")
    func renderGenericParametersAndConstraints() {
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

    @Test("Render closure attributes and effects", arguments: [
        ([], EffectSpecifiers<ThrowingSpecifier>.none, "(Int) -> Void"),
        ([.init("Sendable")], EffectSpecifiers<ThrowingSpecifier>.none, "@Sendable (Int) -> Void"),
        ([.mainActor, .init("Sendable")], EffectSpecifiers<ThrowingSpecifier>.none, "@MainActor @Sendable (Int) -> Void"),
        ([.init("Sendable")], .async, "@Sendable (Int) async -> Void"),
        ([.init("Sendable")], .throws, "@Sendable (Int) throws(any Error) -> Void"),
        ([.init("Sendable")], .throws(.identifier("ReadError")), "@Sendable (Int) throws(ReadError) -> Void"),
        ([.init("Sendable")], EffectSpecifiers<ThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws), "@Sendable (Int) async throws(any Error) -> Void"),
    ] as [([AttributeDescriptor], EffectSpecifiers<ThrowingSpecifier>, String)])
    func renderClosure(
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

    @Test(arguments: [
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
    ])
    func namedConstants(value: Double, expected: String) {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        #expect(result == expected)
    }

    @Test func nan() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(.nan), into: &writer)
        }
        #expect(result == "Double.nan")
    }

    @Test func signalingNaN() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(.signalingNaN), into: &writer)
        }
        #expect(result == "Double.signalingNaN")
    }

    @Test func negativeNaNHasNoSign() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(-Double.nan), into: &writer)
        }
        #expect(result == "Double.nan")
    }

    @Test(arguments: [1.0, -1.0, 1.5, -1.5, 0.1, 1e-5, 1e300, -1e300, 123456789.123456789])
    func ordinaryValuesRoundTrip(value: Double) throws {
        let output = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        #expect(!output.hasPrefix("--"))
        let parsed = try #require(Double(output))
        #expect(parsed == value)
    }

    @Test(arguments: [0.5, 2.0, 1e-5])
    func negativeHasExactlyOneMinus(value: Double) {
        let pos = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(-value), into: &writer)
        }
        #expect(result == "-" + pos)
    }

    @Test(arguments: [.nan, .infinity, -.infinity, 0, -0.0, 42])
    func outputIsAlwaysNonEmpty(value: Double) {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.double(value), into: &writer)
        }
        #expect(result.isEmpty == false)
    }

    @Test func decimalIntegerLiteral() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.decimal(1234)), into: &writer)
        }
        #expect(result == "1234")
    }

    @Test func hexadecimalIntegerLiteral() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.hexadecimal(0x4096Ee)), into: &writer)
        }
        #expect(result == "0x4096ee")
    }

    @Test func binaryIntegerLiteral() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.binary(0b100)), into: &writer)
        }
        #expect(result == "0b100")
    }

    @Test func octalIntegerLiteral() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.integer(.octal(0o12345)), into: &writer)
        }
        #expect(result == "0o12345")
    }

    @Test func renderEmptyArrayLiteral() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.array([]), into: &writer)
        }
        #expect(result == "[]")
    }

    @Test func renderArrayLiteral() {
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

    @Test func renderEmptyDictionaryLiteral() {
        let result = RenderTest.renderLine { writer in
            CodeRenderingSupport.renderLiteral(.dictionary([]), into: &writer)
        }
        #expect(result == "[:]")
    }

    @Test func renderDictionaryLiteral() {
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
