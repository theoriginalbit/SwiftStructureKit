//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FunctionStorage: Sendable {
    let comment: DocCommentDescriptor?
    let attributes: [AttributeDescriptor]
    let modifiersMutator: (any _FunctionDescriptorMutator)?
    let identifier: String // TODO: replace with _Identifier
    let parameters: ParametersList
    let genericParameters: [GenericParameterDescriptor]
    let genericRequirements: [TypeConstraintDescriptor]
    let effectsMutator: any _FunctionDescriptorMutator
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
            writer.token("func")
            writer.token(SwiftIdentifier.sanitized(identifier))

            CodeRenderingSupport.renderGenericSignature(genericParameters, to: &writer)
            ParametersListRenderer.render(parameters, into: &writer)

            effectsMutator.write(to: &writer)

            if let returns {
                writer.punctuation(.arrow)
                writer.token(CodeRenderingSupport.renderedType(returns))
            }

            CodeRenderingSupport.renderGenericRequirements(genericRequirements, to: &writer)

            if let body {
                writer.block(body)
            }
        }
    }
}
