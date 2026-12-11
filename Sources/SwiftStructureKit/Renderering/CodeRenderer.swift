//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Foundation

public struct CodeRenderer<T: Renderable> {
    public let style: CodeIndentStyle
    private let renderable: T

    public init(
        indentUsing style: CodeIndentStyle = .spaces(4),
        _ renderable: () -> T,
    ) {
        self.style = style
        self.renderable = renderable()
    }

    public func data() -> Data {
        var writer = CodeWriter(indentUsing: style)
        renderable.render(to: &writer)
        return writer.rendered()
    }

    public func string() -> String {
        String(decoding: data(), as: UTF8.self)
    }

    public func write(to url: URL) throws {
        try data().write(to: url, options: .atomic)
    }
}
