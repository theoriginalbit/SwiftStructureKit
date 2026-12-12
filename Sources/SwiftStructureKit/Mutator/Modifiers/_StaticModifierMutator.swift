//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _StaticModifierMutator {}

extension _StaticModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write("static")
    }
}
