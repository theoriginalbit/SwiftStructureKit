//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct SubscriptRendererTests {
    @Test func `render protocol getter subscript`() {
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

    @Test func `render static protocol getter subscript`() {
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

    @Test func `render protocol getter effects subscript`() {
        let descriptor = ProtocolSubscriptDescriptor(
            parameters: [.init("index", label: "for", type: .int)],
            returns: .string,
            effects: .throws,
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            subscript(for index: Int) -> String { get throws(any Error) }

            """)
    }

    @Test func `render static protocol getter effects subscript`() {
        let descriptor = ProtocolSubscriptDescriptor(
            isStatic: true,
            parameters: [.init("index", type: .int)],
            returns: .identifier("Element"),
            effects: .throws,
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            static subscript(index: Int) -> Element { get throws(any Error) }

            """)
    }

    @Test func `render protocol getter setter subscript`() {
        let descriptor = ProtocolSubscriptDescriptor(
            parameters: [.init("index", label: "for", type: .int)],
            returns: .string,
            hasSetter: true,
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            subscript(for index: Int) -> String { get set }

            """)
    }

    @Test func `render static protocol getter setter subscript`() {
        let descriptor = ProtocolSubscriptDescriptor(
            isStatic: true,
            parameters: [.init("index", type: .int)],
            returns: .identifier("Element"),
            hasSetter: true,
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            static subscript(index: Int) -> Element { get set }

            """)
    }

    @Test func `render subscript getter function`() {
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

    @Test func `render subscript getter setter function`() {
        let function = SubscriptDescriptor(
            parameters: [.init("index", label: "for", type: .int)],
            returns: .string,
        ) {
            StatementDescriptor.return(.memberAccess(.selfMember("storage")))
        } setter: {
            StatementDescriptor.assignment(.selfMember("storage"), .identifier("newValue"))
        }
        let output = RenderTest.render {
            function
        }
        expectRendered(output, equals: """
            subscript(for index: Int) -> String {
                get {
                    return self.storage
                }
                set {
                    self.storage = newValue
                }
            }

            """)
    }
}
