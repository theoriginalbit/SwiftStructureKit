//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct StructRendererTests {
    @Test func `render basic empty struct`() {
        let structDescriptor = StructDescriptor("SimpleStruct") {}
        let output = RenderTest.render { writer in
            StructRenderer.render(structDescriptor, to: &writer)
        }
        expectRendered(output, equals: """
            struct SimpleStruct {}

            """)
    }

    @Test func `render struct with access modifier, generic types, and conformances`() {
        let structDescriptor = StructDescriptor(
            "GenericContainer",
            accessModifier: .public,
            attributes: [.mainActor, .frozen, .available(.init(iOS: 17))],
            genericParameters: ["T", "U"],
            conformances: [.sendable, .equatable],
        ) {}
        let output = RenderTest.render { writer in
            StructRenderer.render(structDescriptor, to: &writer)
        }
        expectRendered(output, equals: """
            @MainActor
            @frozen
            @available(iOS 17, *)
            public struct GenericContainer<T, U>: Sendable, Equatable {}

            """)
    }

    @Test func `render generic parameter constraints and where requirements`() {
        let structDescriptor = StructDescriptor(
            "F",
            genericParameters: ["T", "N"],
            genericRequirements: [
                TypeConstraintDescriptor("T", conformsTo: .equatable)
            ]
        ) {}
        let output = RenderTest.render { writer in
            StructRenderer.render(structDescriptor, to: &writer)
        }

        expectRendered(output, equals: """
            struct F<T, N> where T: Equatable {}

            """)
    }

    @Test func `render struct with doc comment`() {
        let structDescriptor = StructDescriptor(
            "UserModel",
            comment: "A user model.\n\nReplicates the server model.",
        ) {}
        let output = RenderTest.render { writer in
            StructRenderer.render(structDescriptor, to: &writer)
        }
        expectRendered(output, equals: """
            /// A user model.
            ///
            /// Replicates the server model.
            struct UserModel {}

            """)
    }

    @Test func `render struct with members`() {
        let structDescriptor = StructDescriptor("User") {
            DeclarationDescriptor.initializer(
                accessModifier: .public,
                parameters: [.init("id", type: .string)]
            ) {}
            FunctionDescriptor(
                comment: "Gets the identifier.",
                accessModifier: .public,
                name: "getIdentifier",
                returns: .string,
            ) {
                StatementDescriptor.return(.literal(.string("123")))
            }
        }
        let output = RenderTest.render { writer in
            StructRenderer.render(structDescriptor, to: &writer)
        }
        expectRendered(output, equals: """
            struct User {
                public init(id: String) {}

                /// Gets the identifier.
                public func getIdentifier() -> String {
                    return "123"
                }
            }

            """)
    }
}
