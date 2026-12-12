//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FunctionEffectsMutator: _RendererMutator<FunctionEffectsScope> {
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
        case let .left(effects): write(effects, to: &writer)
        case let .right(effects): write(effects, to: &writer)
        }
    }

    private func write(_ effects: EffectSpecifiers<ThrowingSpecifier>, to writer: inout CodeWriter) {
        guard effects.hasEffects else {
            return
        }
        if effects.isAsync {
            writer.write("async")
        }
        switch effects.throwingSpecifier {
        case .none: break
        case let .typed(type):
            writer.write("throws")
            writer.write(.leftParen)
            writer.write(CodeRenderingSupport.renderedType(type))
            writer.write(.rightParen)
        }
    }

    private func write(_ effects: EffectSpecifiers<FunctionThrowingSpecifier>, to writer: inout CodeWriter) {
        guard effects.hasEffects else {
            return
        }
        if effects.isAsync {
            writer.write("async")
        }
        switch effects.throwingSpecifier {
        case .none: break
        case let .typed(type):
            writer.write("throws")
            writer.write(.leftParen)
            writer.write(CodeRenderingSupport.renderedType(type))
            writer.write(.rightParen)
        case .rethrows:
            writer.write("rethrows")
        }
    }
}
