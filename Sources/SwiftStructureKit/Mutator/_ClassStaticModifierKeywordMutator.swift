//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _ClassStaticModifierKeywordMutator {
    let modifier: ClassStaticModifier

    init(_ modifier: ClassStaticModifier) {
        self.modifier = modifier
    }
}

extension _ClassStaticModifierKeywordMutator: _FunctionDescriptorMutator {
    func write(to writer: inout LineWriter) {
        switch modifier {
        case .static: writer.token("static")
        case .class: writer.token("class")
        }

    }
}
