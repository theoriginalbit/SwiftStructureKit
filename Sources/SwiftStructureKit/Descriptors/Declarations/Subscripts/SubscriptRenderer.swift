//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum SubscriptRenderer {
    static func render(_ descriptor: SubscriptDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.signature.comment, with: descriptor.signature.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor.signature, to: &line)
            line.block(descriptor.body)
        }
    }

    static func renderSignature(_ descriptor: SubscriptSignatureDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(descriptor, to: &line)
            line.punctuation(.leftBrace)
            line.token("get")
            line.punctuation(.rightBrace)
        }
    }

    private static func renderSignature(_ descriptor: SubscriptSignatureDescriptor, to line: inout LineWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &line)
        }

        if let accessModifier = descriptor.accessModifier {
            line.token(CodeRenderingSupport.renderedAccessModifier(accessModifier))
        }

        if descriptor.isStatic {
            line.token("static")
        }

        line.token("subscript")

        CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &line)
        ParametersListRenderer.render(descriptor.parameters, into: &line)

        if descriptor.effects.hasEffects {
            line.token(CodeRenderingSupport.renderedEffects(descriptor.effects))
        }

        line.punctuation(.arrow)
        line.token(CodeRenderingSupport.renderedType(descriptor.returns))

        CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &line)
    }
}
