//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct InitializerRendererTests {
    @Test func `render standard initializer`() {
        let signature = InitializerSignatureDescriptor(
            accessModifier: .public,
            parameters: [.init("name", type: .string)]
        )
        let output = RenderTest.render { writer in
            InitializerRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "public init(name: String)\n")
    }

    @Test func `render failable initializer`() {
        let signature = InitializerSignatureDescriptor(
            accessModifier: .fileprivate,
            failable: .optional,
            parameters: [.init("raw", label: "_", type: .int)]
        )
        let output = RenderTest.render { writer in
            InitializerRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "fileprivate init?(_ raw: Int)\n")
    }

    @Test func `render forced initializer`() {
        let signature = InitializerSignatureDescriptor(
            accessModifier: .fileprivate,
            failable: .forced,
            parameters: [.init("raw", label: "_", type: .int)]
        )
        let output = RenderTest.render { writer in
            InitializerRenderer.renderSignature(signature, to: &writer)
        }
        expectRendered(output, equals: "fileprivate init!(_ raw: Int)\n")
    }
}
