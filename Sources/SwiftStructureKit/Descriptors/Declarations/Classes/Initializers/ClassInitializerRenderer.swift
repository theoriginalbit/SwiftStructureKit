//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ClassInitializerRenderer {
    static func render(_ descriptor: ClassInitializerDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor, to: &line)
            line.block(descriptor.body)
        }
    }

    private static func renderSignature(_ descriptor: ClassInitializerDescriptor, to line: inout LineWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &line)
        }

        if let accessModifier = descriptor.accessModifier {
            line.token(ClassRenderer.renderedAccessModifier(accessModifier, isFinal: false))
        }

        switch descriptor.inheritance {
        case .none: break
        case .required: line.token("required")
        case .override: line.token("override")
        }

        if descriptor.isConvenience {
            line.token("convenience")
        }

        line.token("init")
        switch descriptor.failable {
        case .none: break
        case .optional:
            line.punctuation(.Postfix.questionMark)
        case .forced:
            line.punctuation(.Postfix.exclamationMark)
        }

        CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &line)
        ParametersListRenderer.render(descriptor.parameters, into: &line)

        if descriptor.effects.hasEffects {
            line.token(CodeRenderingSupport.renderedEffects(descriptor.effects))
        }

        CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &line)
    }
}
