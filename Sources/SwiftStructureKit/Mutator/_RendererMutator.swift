//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum DeclarationModifierScope {}
enum FunctionEffectsScope {}

protocol _RendererMutator<Scope>: Sendable {
    associatedtype Scope: Sendable

    func write(to writer: inout CodeWriter)
}

extension _RendererMutator where Scope == DeclarationModifierScope {
    func stripProtocolInvalidModifiers() -> (any _RendererMutator<DeclarationModifierScope>)? {
        Self._stripProtocolInvalidModifiers(self)
    }

    private static func _stripProtocolInvalidModifiers(_ mutator: any _RendererMutator<DeclarationModifierScope>) -> (any _RendererMutator<DeclarationModifierScope>)? {
        switch mutator {
        case let list as _RendererMutatorList<DeclarationModifierScope>:
            // Recursively sanitise lists
            return _RendererMutatorList {
                for mutator in list.mutators {
                    _stripProtocolInvalidModifiers(mutator)
                }
            }
        case is _AccessModifierMutator:
            // Access modifiers are not allowed
            return nil
        case is _ClassAccessModifierMutator:
            // Class access modifiers are not allowed
            return nil
        case let mutator as _ClassStaticModifierMutator:
            switch mutator.modifier {
            case .class:
                // The class static modifier is not allowed, but static is so make it static
                return _StaticModifierMutator()
            case .static:
                // The static modifier is allowed
                return mutator
            }
        case is _FinalModifierMutator:
            // The final keyword is not allowed
            return nil
        case is _FunctionEffectsMutator:
            assertionFailure("Function effects mutator found when processing modifiers mutator")
            return nil
        case is _NonisolatedModifierMutator:
            // The nonisolated keyword is allowed
            return mutator
        case is _OverrideModifierMutator:
            // The override keyword is not allowed
            return nil
        case is _StaticModifierMutator:
            // The static modifier is allowed
            return mutator
        default:
            assertionFailure("Unhandled mutator: \(type(of: mutator))")
            return nil
        }
    }
}
