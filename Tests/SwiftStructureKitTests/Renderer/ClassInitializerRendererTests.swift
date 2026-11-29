//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct ClassInitializerRendererTests {
    @Test("Render standard class initializer") func renderStandardInitializer() {
        let descriptor = ClassInitializerDescriptor(
            accessModifier: .public,
            parameters: [.init("name", type: .string)]
        ) {}
        let output = RenderTest.render { writer in
            ClassInitializerRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: "public init(name: String) {}\n")
    }

    @Test("Render failable class initializer") func renderFailableInitializer() {
        let descriptor = ClassInitializerDescriptor(
            accessModifier: .fileprivate,
            failable: .optional,
            parameters: [.init("raw", label: "_", type: .int)]
        ) {}
        let output = RenderTest.render { writer in
            ClassInitializerRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: "fileprivate init?(_ raw: Int) {}\n")
    }

    @Test("Render forced class initializer") func renderForcedInitializer() {
        let descriptor = ClassInitializerDescriptor(
            accessModifier: .fileprivate,
            failable: .forced,
            parameters: [.init("raw", label: "_", type: .int)]
        ) {}
        let output = RenderTest.render { writer in
            ClassInitializerRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: "fileprivate init!(_ raw: Int) {}\n")
    }

    @Test("Render required convenience class initializer") func renderRequiredConvenienceInitializer() {
        let descriptor = ClassInitializerDescriptor(
            accessModifier: .public,
            inheritance: .required,
            isConvenience: true,
            parameters: [.init("name", type: .string)]
        ) {}
        let output = RenderTest.render { writer in
            ClassInitializerRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: "public required convenience init(name: String) {}\n")
    }

    @Test("Render override class initializer") func renderOverrideInitializer() {
        let descriptor = ClassInitializerDescriptor(inheritance: .override)
        let output = RenderTest.render { writer in
            ClassInitializerRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: "override init() {}\n")
    }
}
