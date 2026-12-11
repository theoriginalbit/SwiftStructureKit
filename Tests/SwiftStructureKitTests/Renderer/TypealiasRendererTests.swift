//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct TypealiasRendererTests {
    @Test func `render typealias`() {
        let descriptor = TypealiasDescriptor(
            "StringAlias",
            assignedType: .string,
        )
        let output = RenderTest.render { writer in
            TypealiasRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            typealias StringAlias = String

            """)
    }

    @Test func `render access modifier and composed assigned types`() {
        let descriptor = TypealiasDescriptor(
            "Value",
            accessModifier: .public,
            attributes: [.available(.init(macOS: 15))],
            assignedTypes: [.sendable, .equatable],
        )
        let output = RenderTest.render { writer in
            TypealiasRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            @available(macOS 15, *)
            public typealias Value = Sendable & Equatable

            """)
    }

    @Test func `render generic typealias`() {
        let descriptor = TypealiasDescriptor(
            "Pair",
            genericParameters: [
                "T",
                GenericParameterDescriptor("U", constraint: .sendable)
            ],
            assignedType: .tuple(.identifier("T"), .identifier("U")),
        )
        let output = RenderTest.render { writer in
            TypealiasRenderer.render(descriptor, to: &writer)
        }

        expectRendered(output, equals: """
            typealias Pair<T, U: Sendable> = (T, U)

            """)
    }
}
