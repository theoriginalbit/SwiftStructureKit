//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _OverrideModifierMutator {}

extension _OverrideModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write("override")
    }
}
