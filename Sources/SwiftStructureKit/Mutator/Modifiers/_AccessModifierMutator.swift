//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _AccessModifierMutator {
    let accessModifier: AccessModifierDescriptor

    init?(_ accessModifier: AccessModifierDescriptor?) {
        if let accessModifier {
            self.accessModifier = accessModifier
        } else {
            return nil
        }
    }
}

extension _AccessModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write(rendered())
    }

    private func rendered() -> String {
        switch accessModifier {
        case .public: "public"
        case .package: "package"
        case .internal: "internal"
        case .fileprivate: "fileprivate"
        case .private: "private"
        }
    }
}
