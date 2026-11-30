//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.declaration)) struct AvailabilityArgumentDescriptorTests {
    @Test func `render and compile platform availability`() async {
        let attribute = AttributeDescriptor.available(AvailabilityArgumentsList(iOS: 13.1))
        let output = TokenWriter.render { writer in
            AttributeRenderer.render(attribute, to: &writer)
        }
        expectRendered(output, equals: "@available(iOS 13.1, *)")

        // I am unsure if swiftc actually validates the attribute, but no harm in trying
        await assertCompilation(renderAppliedToFunction(attribute))
    }

    @Test func `ender and compile platform availability with multiple platforms`() async {
        let attribute = AttributeDescriptor.available(AvailabilityArgumentsList(iOS: 16.0, macOS: 26.0))
        let output = TokenWriter.render { writer in
            AttributeRenderer.render(attribute, to: &writer)
        }
        expectRendered(output, equals: "@available(iOS 16.0, macOS 26.0, *)")

        // I am unsure if swiftc actually validates the attribute, but no harm in trying
        await assertCompilation(renderAppliedToFunction(attribute))
    }

    @Test func `render and compile noasync availability`() async {
        let attribute = AttributeDescriptor.available(.wildcard, .noasync)
        let output = TokenWriter.render { writer in
            AttributeRenderer.render(attribute, to: &writer)
        }
        expectRendered(output, equals: "@available(*, noasync)")

        // I am unsure if swiftc actually validates the attribute, but no harm in trying
        await assertCompilation(renderAppliedToFunction(attribute))
    }

    private func renderAppliedToFunction(_ attribute: AttributeDescriptor) -> String {
        let descriptor = FunctionDescriptor(
            attributes: [attribute],
            name: "attributeTestFunction",
        )
        return RenderTest.render { writer in
            FunctionRenderer.render(descriptor, to: &writer)
        }
    }
}
