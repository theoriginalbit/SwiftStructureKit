//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import SwiftStructureKitTestSupport
import Testing
@testable import SwiftStructureKit

@Suite(.tags(.renderer)) struct CompilerControlRendererTests {
    @Test func `warning control renders as expected`() {
        // Explicit form:
        // CompilerControlDescriptor.directive(DiagnosticDirectiveDescriptor.warning(_:))
        //
        // Will be using StatementDescriptor factory for coverage
        let descriptor = StatementDescriptor.warning("This is just a warning")
        let output = RenderTest.render { writer in
            StatementRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: """
            #warning("This is just a warning")
            
            """)
    }

    @Test func `error control renders as expected`() {
        // Explicit form:
        // CompilerControlDescriptor.directive(DiagnosticDirectiveDescriptor.error(_:))
        //
        // Will be using StatementDescriptor factory for coverage
        let descriptor = StatementDescriptor.error("Unsupportive platform")
        let output = RenderTest.render { writer in
            StatementRenderer.render(descriptor, to: &writer)
        }
        expectRendered(output, equals: """
            #error("Unsupportive platform")

            """)
    }
}
