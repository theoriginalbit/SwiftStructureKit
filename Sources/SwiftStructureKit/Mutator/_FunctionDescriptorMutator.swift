//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

protocol _FunctionDescriptorMutator: Sendable {
    func write(to writer: inout CodeWriter)
}

extension _FunctionDescriptorMutator {
    func stripProtocolInvalidModifiers() -> (any _FunctionDescriptorMutator)? {
        Self.stripProtocolInvalidModifiers(self)
    }

    static func stripProtocolInvalidModifiers(_ mutator: any _FunctionDescriptorMutator) -> (any _FunctionDescriptorMutator)? {
        switch mutator {
        case let list as _FunctionDescriptorMutatorsList:
            // Recursively sanitise lists
            return _FunctionDescriptorMutatorsList {
                for mutator in list.mutators {
                    stripProtocolInvalidModifiers(mutator)
                }
            }
        case is _AccessModifierMutator:
            // Access modifiers are not allowed
            return nil
        case is _ClassAccessModifierMutator:
            // Class access modifiers are not allowed
            return nil
        case let mutator as _ClassStaticModifierKeywordMutator:
            switch mutator.modifier {
            case .class:
                // The class static modifier is not allowed, but static is so make it static
                return _StaticKeywordMutator()
            case .static:
                // The static modifier is allowed
                return mutator
            }
        case is _FinalKeywordMutator:
            // The final keyword is not allowed
            return nil
        case is _FunctionEffectsMutator:
            assertionFailure("Function effects mutator found when processing modifiers mutator")
            return nil
        case is _NonisolatedKeywordMutator:
            // The nonisolated keyword is allowed
            return mutator
        case is _OverrideKeywordMutator:
            // The override keyword is not allowed
            return nil
        case is _StaticKeywordMutator:
            // The static modifier is allowed
            return mutator
        default:
            assertionFailure("Unhandled mutator: \(type(of: mutator))")
            return nil
        }
    }
}
