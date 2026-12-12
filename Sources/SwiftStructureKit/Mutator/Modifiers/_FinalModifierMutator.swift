//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FinalModifierMutator {}

extension _FinalModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write("final")
    }
}
