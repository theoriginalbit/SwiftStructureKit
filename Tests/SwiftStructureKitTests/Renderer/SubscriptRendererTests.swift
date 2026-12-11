//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct SubscriptRendererTests {
    @Test func `render subscripts`() {
        let descriptor = ProtocolSubscriptDescriptor(
            parameters: [.init("index", label: "for", type: .int)],
            returns: .string,
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            subscript(for index: Int) -> String { get }

            """)
    }

    @Test func `render static subscripts`() {
        let descriptor = ProtocolSubscriptDescriptor(
            isStatic: true,
            parameters: [.init("index", type: .int)],
            returns: .identifier("Element"),
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            static subscript(index: Int) -> Element { get }

            """)
    }

    @Test func `render subscript function`() {
        let function = SubscriptDescriptor(
            parameters: [.init("index", label: "for", type: .int)],
            returns: .string,
        ) {
            StatementDescriptor.return(.raw("internal[index]"))
        }
        let output = RenderTest.render {
            function
        }
        expectRendered(output, equals: """
            subscript(for index: Int) -> String {
                return internal[index]
            }

            """)
    }
}
