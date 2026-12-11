//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct ExtensionRendererTests {
    @Test func `render an empty extension`() {
        let descriptor = ExtensionDescriptor("Point")
        let output = RenderTest.render { writer in
            ExtensionRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            extension Point {}

            """)
    }

    @Test func `render conformances before the where clause, with no generic parameter clause`() {
        let descriptor = ExtensionDescriptor(
            "Array",
            comment: "Describes every element.",
            attributes: [
                .available(.platformVersion(platformName: .iOS, version: 17), .wildcard),
            ],
            conformances: [
                "CustomStringConvertible",
                .sendable,
            ],
            genericRequirements: [
                TypeConstraintDescriptor("Element", conformsTo: "CustomStringConvertible"),
            ],
        )
        let output = RenderTest.render { writer in
            ExtensionRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            /// Describes every element.
            @available(iOS 17, *)
            extension Array: CustomStringConvertible, Sendable where Element: CustomStringConvertible {}

            """)
    }

    @Test func `render an access modifier on an extension without conformances`() {
        let descriptor = ExtensionDescriptor(
            "Array",
            accessModifier: .public,
            genericRequirements: [
                TypeConstraintDescriptor("Element", conformsTo: .equatable),
            ]) {
                FunctionDescriptor(name: "reset") {}
            }
        let output = RenderTest.render { writer in
            ExtensionRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            public extension Array where Element: Equatable {
                func reset() {}
            }

            """)
    }

    static let renderExtendedTypeArguments = [
        (TypeReference.identifier("Foundation.Date"), "extension Foundation.Date {}\n"),
        (.generic("Dictionary", arguments: [.string, .int]), "extension Dictionary<String, Int> {}\n"),
        (.array(.int), "extension Array<Int> {}\n"),
        (.optional("Wrapped"), "extension Optional<Wrapped> {}\n"),
        (.identifier("protocol"), "extension `protocol` {}\n"),
    ]

    @Test(arguments: Self.renderExtendedTypeArguments) func `render the extended type as a type reference`(type: TypeReference, expected: String) {
        let descriptor = ExtensionDescriptor(type)
        let output = RenderTest.render { writer in
            ExtensionRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: expected)
    }

    @Test func `render members separated by blank lines, including static storage`() {
        let descriptor = ExtensionDescriptor("Point", conformances: ["CustomStringConvertible"]) {
            PropertyDescriptor.let("origin", isStatic: true, type: "Point", defaultValue: .raw("Point()"))

            PropertyDescriptor.computed("description", type: .string) {
                StatementDescriptor.return(.literal(.string("point")))
            }

            FunctionDescriptor(name: "reset") {}
        }
        let output = RenderTest.render { writer in
            ExtensionRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            extension Point: CustomStringConvertible {
                static let origin: Point = Point()

                var description: String {
                    return "point"
                }

                func reset() {}
            }

            """)
    }
}
