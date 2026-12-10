//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum InitializerRenderer {
    static func render(_ descriptor: InitializerDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.signature.comment, with: descriptor.signature.parameters, to: &writer)

        writer.writeLine { writer in
            _renderSignature(descriptor.signature, to: &writer)
            writer.block(descriptor.body)
        }
    }

    static func renderSignature(_ descriptor: InitializerSignatureDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(descriptor.comment, with: descriptor.parameters, to: &writer)

        writer.writeLine { writer in
            _renderSignature(descriptor, to: &writer)
        }
    }

    private static func _renderSignature(_ descriptor: InitializerSignatureDescriptor, to writer: inout CodeWriter) {
        for attribute in descriptor.attributes {
            AttributeRenderer.render(attribute, to: &writer)
        }

        if let accessModifier = descriptor.accessModifier {
            writer.write(CodeRenderingSupport.renderedAccessModifier(accessModifier))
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
