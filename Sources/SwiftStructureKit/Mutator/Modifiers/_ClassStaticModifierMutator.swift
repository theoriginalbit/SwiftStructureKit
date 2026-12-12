//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _ClassStaticModifierMutator {
    let modifier: ClassStaticModifier

    init(_ modifier: ClassStaticModifier) {
        self.modifier = modifier
    }
}

extension _ClassStaticModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        switch modifier {
        case .static: writer.write("static")
        case .class: writer.write("class")
        }

    }
}
