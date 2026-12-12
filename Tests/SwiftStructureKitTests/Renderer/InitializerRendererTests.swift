//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct InitializerRendererTests {
    @Test func `render standard initializer`() {
        let descriptor = InitializerDescriptor(
            accessModifier: .public,
            parameters: [.init("name", type: .string)]
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            public init(name: String) {}

            """)
    }

    @Test func `render failable initializer`() {
        let descriptor = InitializerDescriptor(
            accessModifier: .fileprivate,
            failable: .optional,
            parameters: [.init("raw", label: "_", type: .int)]
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            fileprivate init?(_ raw: Int) {}

            """)
    }

    @Test func `render forced initializer`() {
        let descriptor = InitializerDescriptor(
            accessModifier: .fileprivate,
            failable: .forced,
            parameters: [.init("raw", label: "_", type: .int)]
        )
        let output = RenderTest.render {
            descriptor
        }
        expectRendered(output, equals: """
            fileprivate init!(_ raw: Int) {}

            """)
    }
}
