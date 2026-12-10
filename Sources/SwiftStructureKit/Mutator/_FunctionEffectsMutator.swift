//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FunctionEffectsMutator: _FunctionDescriptorMutator {
    let effects: EffectSpecifiers<FunctionThrowingSpecifier>

    init(_ effects: EffectSpecifiers<FunctionThrowingSpecifier>) {
        self.effects = effects
    }

    func write(to writer: inout CodeWriter) {
        if effects.hasEffects {
            writer.write(CodeRenderingSupport.renderedEffects(effects))
        }
    }
}

extension _FunctionDescriptorMutator where Self == _FunctionEffectsMutator {
    static func mutate(with effects: EffectSpecifiers<FunctionThrowingSpecifier>) -> Self {
        Self(effects)
    }
}
