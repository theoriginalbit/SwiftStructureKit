//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _ClassAccessModifierMutator {
    let accessModifier: ClassAccessModifierDescriptor
    let isFinal: Bool

    init?(_ accessModifier: ClassAccessModifierDescriptor?, isFinal: Bool) {
        if let accessModifier {
            self.accessModifier = accessModifier
            self.isFinal = isFinal
        } else {
            return nil
        }
    }
}

extension _ClassAccessModifierMutator: _FunctionDescriptorMutator {
    func write(to writer: inout LineWriter) {
        writer.token(rendered())
    }

    private func rendered() -> String {
        switch accessModifier {
        case .open: if isFinal { "public" } else { "open" }
        case .public: "public"
        case .package: "package"
        case .internal: "internal"
        case .fileprivate: "fileprivate"
        case .private: "private"
        }
    }
}
