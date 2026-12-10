//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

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

    @Test func `render static subscripts`() {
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

    @Test func `render subscript function`() {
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
        expectRendered(output, equals: """
            subscript(for index: Int) -> String {
                return internal[index]
            }

            """)
    }
}
