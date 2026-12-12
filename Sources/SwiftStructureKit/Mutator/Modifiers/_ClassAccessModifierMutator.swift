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

extension _ClassAccessModifierMutator: _RendererMutator<DeclarationModifierScope> {
    func write(to writer: inout CodeWriter) {
        writer.write(rendered())
    }

    private func rendered() -> String {
        switch accessModifier {
        case .open:
            if SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors {
                if isFinal {
                    if SwiftStructureKitSettings.Diagnostics.warnOnAutoCorrection {
                        logger.warning("Auto-correcting access modifier to `public` for final declaration")
                    }
                    return "public"
                } else {
                    return "open"
                }
            } else {
                return "open"
            }
        case .public:
            return "public"
        case .package:
            return "package"
        case .internal:
            return "internal"
        case .fileprivate:
            return "fileprivate"
        case .private:
            return "private"
        }
    }
}
