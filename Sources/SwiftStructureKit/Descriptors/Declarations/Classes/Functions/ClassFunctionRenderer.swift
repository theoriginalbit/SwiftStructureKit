//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ClassFunctionRenderer {
    static func render(_ descriptor: ClassFunctionDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor, to: &line)
            line.block(descriptor.body)
        }
    }

    private static func renderSignature(_ descriptor: ClassFunctionDescriptor, to line: inout LineWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &line)
        }

        if let accessModifier = descriptor.accessModifier {
            line.token(ClassRenderer.renderedAccessModifier(accessModifier, isFinal: descriptor.isFinal))
        }

        if descriptor.isFinal {
            line.token("final")
        }
        if descriptor.isOverride {
            line.token("override")
        }

        renderStaticModifier(descriptor.staticModifier, to: &line)
        line.token("func")
        line.token(SwiftIdentifier.sanitized(descriptor.name))

        CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &line)
        ParametersListRenderer.render(descriptor.parameters, into: &line)

        if descriptor.effects.hasEffects {
            line.token(CodeRenderingSupport.renderedEffects(descriptor.effects))
        }

        if let returns = descriptor.returns {
            line.punctuation(.arrow)
            line.token(CodeRenderingSupport.renderedType(returns))
        }

        CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &line)
    }

    private static func renderStaticModifier(_ staticModifier: ClassFunctionStaticModifier?, to line: inout LineWriter) {
        switch staticModifier {
        case .none: break
        case .static: line.token("static")
        case .class: line.token("class")
        }
    }
}
