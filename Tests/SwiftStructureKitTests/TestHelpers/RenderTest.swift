//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

enum RenderTest {
    static func render(
        indentUsing style: CodeIndentStyle = .spaces(4),
        _ block: (inout CodeWriter) -> Void,
    ) -> String {
        var writer = CodeWriter(indentUsing: style)
        block(&writer)
        return String(decoding: writer.rendered(), as: UTF8.self)
    }

    static func render(
        indentUsing style: CodeIndentStyle = .spaces(4),
        _ block: () -> some Renderable,
    ) -> String {
        let renderer = CodeRenderer(indentUsing: style) {
            block()
        }
        return renderer.string()
    }

    static func renderLine(
        indentUsing style: CodeIndentStyle = .tabs,
        _ block: (inout CodeWriter) -> Void,
    ) -> String {
        let result = render(indentUsing: style) { writer in
            writer.writeLine { writer in
                block(&writer)
            }
        }
        return String(result.dropLast())
    }
}
