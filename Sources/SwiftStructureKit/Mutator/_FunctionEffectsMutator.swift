//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FunctionEffectsMutator: _FunctionDescriptorMutator {
    let effects: Either<
        EffectSpecifiers<ThrowingSpecifier>,
        EffectSpecifiers<FunctionThrowingSpecifier>,
    >

    var hasEffects: Bool {
        switch effects {
        case let .left(effects):
            return effects.hasEffects
        case let .right(effects):
            return effects.hasEffects
        }
    }

    init(_ effects: EffectSpecifiers<FunctionThrowingSpecifier>) {
        self.effects = .right(effects)
    }

    init(_ effects: EffectSpecifiers<ThrowingSpecifier>) {
        self.effects = .left(effects)
    }

    func write(to writer: inout CodeWriter) {
        switch effects {
        case let .left(effects):
            if effects.hasEffects {
                writer.write(CodeRenderingSupport.renderedEffects(effects))
            }
        case let .right(effects):
            if effects.hasEffects {
                writer.write(CodeRenderingSupport.renderedEffects(effects))
            }
        }
    }
}

extension _FunctionDescriptorMutator where Self == _FunctionEffectsMutator {
    static func mutate(with effects: EffectSpecifiers<FunctionThrowingSpecifier>) -> Self {
        Self(effects)
    }

    static func mutate(with effects: EffectSpecifiers<ThrowingSpecifier>) -> Self {
        Self(effects)
    }
}
