//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FunctionStorage: Sendable {
    let comment: DocCommentDescriptor?
    let attributes: [AttributeDescriptor]
    let modifiersMutator: (any _RendererMutator<DeclarationModifierScope>)?
    let identifier: String // TODO: replace with _Identifier
    let parameters: ParametersList
    let genericParameters: [GenericParameterDescriptor]
    let genericRequirements: [TypeConstraintDescriptor]
    let effectsMutator: _FunctionEffectsMutator
    let returns: TypeReference?
    let body: CodeBlockDescriptor?

    func render(to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(comment, with: parameters, to: &writer)

        writer.writeLine { writer in
            for attribute in attributes {
                AttributeRenderer.render(attribute, to: &writer)
            }

            if let modifiersMutator {
                modifiersMutator.write(to: &writer)
            }
            writer.write("func")
            writer.write(SwiftIdentifier.sanitized(identifier))

            CodeRenderingSupport.renderGenericSignature(genericParameters, to: &writer)
            ParametersListRenderer.render(parameters, into: &writer)

            effectsMutator.write(to: &writer)

            if let returns {
                writer.write(.arrow)
                writer.write(CodeRenderingSupport.renderedType(returns))
            }

            CodeRenderingSupport.renderGenericRequirements(genericRequirements, to: &writer)

            if let body {
                writer.block(body)
            }
        }
    }
}
