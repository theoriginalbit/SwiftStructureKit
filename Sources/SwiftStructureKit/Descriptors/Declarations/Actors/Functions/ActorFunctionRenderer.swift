//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ActorFunctionRenderer {
    static func render(_ descriptor: ActorFunctionDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor, to: &line)
            line.block(descriptor.body)
        }
    }

    private static func renderSignature(_ descriptor: ActorFunctionDescriptor, to line: inout LineWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &line)
        }

        if let accessModifier = descriptor.accessModifier {
            line.token(CodeRenderingSupport.renderedAccessModifier(accessModifier))
        }

        line.token("final")
        if descriptor.isNonisolated {
            line.token("nonisolated")
        }
        if descriptor.isStatic {
            line.token("static")
        }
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
}
