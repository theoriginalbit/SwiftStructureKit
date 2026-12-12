//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _ClassInitializerInheritanceMutator {
    let descriptor: ClassInitializerInheritanceDescriptor

    init(_ descriptor: ClassInitializerInheritanceDescriptor) {
        self.descriptor = descriptor
    }
}

extension _ClassInitializerInheritanceMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        switch descriptor {
        case .required:
            writer.write("required")
        case .override:
            writer.write("override")
        }
    }
}
