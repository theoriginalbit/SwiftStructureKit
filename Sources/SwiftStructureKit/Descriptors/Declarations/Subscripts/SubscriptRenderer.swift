//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum SubscriptRenderer {
    static func render(_ descriptor: SubscriptDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.signature.comment, with: descriptor.signature.parameters, to: &writer)

        writer.writeLine { writer in
            _renderSignature(descriptor.signature, to: &writer)
            writer.block(descriptor.body)
        }
    }

    static func renderSignature(_ descriptor: SubscriptSignatureDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { writer in
            _renderSignature(descriptor, to: &writer)
            writer.write(.leftBrace)
            writer.write("get")
            writer.write(.rightBrace)
        }
    }

    private static func _renderSignature(_ descriptor: SubscriptSignatureDescriptor, to writer: inout CodeWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &writer)
        }

        if let accessModifier = descriptor.accessModifier {
            writer.write(CodeRenderingSupport.renderedAccessModifier(accessModifier))
        }

        if descriptor.isStatic {
            writer.write("static")
        }

        writer.write("subscript")

        CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &writer)
        ParametersListRenderer.render(descriptor.parameters, into: &writer)

        if descriptor.effects.hasEffects {
            writer.write(CodeRenderingSupport.renderedEffects(descriptor.effects))
        }

        writer.write(.arrow)
        writer.write(CodeRenderingSupport.renderedType(descriptor.returns))

        CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &writer)
    }
}
