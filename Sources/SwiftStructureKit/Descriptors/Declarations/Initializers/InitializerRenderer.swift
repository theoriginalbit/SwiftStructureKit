//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum InitializerRenderer {
    static func render(_ descriptor: InitializerDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.signature.comment, with: descriptor.signature.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor.signature, to: &line)
            line.block(descriptor.body)
        }
    }

    static func renderSignature(_ descriptor: InitializerSignatureDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor, to: &line)
        }
    }

    private static func renderSignature(_ descriptor: InitializerSignatureDescriptor, to line: inout LineWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &line)
        }

        if let accessModifier = descriptor.accessModifier {
            line.token(CodeRenderingSupport.renderedAccessModifier(accessModifier))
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
