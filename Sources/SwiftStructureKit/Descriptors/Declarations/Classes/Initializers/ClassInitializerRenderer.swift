//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ClassInitializerRenderer {
    static func render(_ descriptor: ClassInitializerDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { writer in
            renderSignature(descriptor, to: &writer)
            writer.block(descriptor.body)
        }
    }

    private static func renderSignature(_ descriptor: ClassInitializerDescriptor, to writer: inout CodeWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &writer)
        }

        if let accessModifier = descriptor.accessModifier {
            writer.write(ClassRenderer.renderedAccessModifier(accessModifier, isFinal: false))
        }

        switch descriptor.inheritance {
        case .none: break
        case .required: writer.write("required")
        case .override: writer.write("override")
        }

        if descriptor.isConvenience {
            writer.write("convenience")
        }

        writer.write("init")
        switch descriptor.failable {
        case .none: break
        case .optional:
            writer.write(.Postfix.questionMark)
        case .forced:
            writer.write(.Postfix.exclamationMark)
        }

        CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &writer)
        ParametersListRenderer.render(descriptor.parameters, into: &writer)

        if descriptor.effects.hasEffects {
            writer.write(CodeRenderingSupport.renderedEffects(descriptor.effects))
        }

        CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &writer)
    }
}
