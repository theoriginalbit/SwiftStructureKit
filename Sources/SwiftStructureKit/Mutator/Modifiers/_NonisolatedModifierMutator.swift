//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _NonisolatedModifierMutator {}

extension _NonisolatedModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write("nonisolated")
    }
}
