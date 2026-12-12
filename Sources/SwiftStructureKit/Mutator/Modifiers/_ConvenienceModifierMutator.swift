//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _ConvenienceModifierMutator {}

extension _ConvenienceModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write("convenience")
    }
}
