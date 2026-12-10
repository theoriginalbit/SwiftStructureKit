//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Foundation

public func CodeRenderer(indentUsing style: CodeIndentStyle = .spaces(4), _ renderable: some Renderable) -> Data {
    var writer = CodeWriter(indentUsing: style)
    renderable.render(to: &writer)
    return writer.rendered()
}

public func CodeRenderer(indentUsing style: CodeIndentStyle = .spaces(4), _ renderable: () -> some Renderable) -> Data {
    var writer = CodeWriter(indentUsing: style)
    renderable().render(to: &writer)
    return writer.rendered()
}
