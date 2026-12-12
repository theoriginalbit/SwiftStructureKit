//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _InitializerStorage: Sendable {
    let comment: DocCommentDescriptor?
    let attributes: [AttributeDescriptor]
    let modifiersMutator: (any _RendererMutator<DeclarationModifierScope>)?
    let failable: InitializerFailableDescriptor?
    let parameters: ParametersList
    let genericParameters: [GenericParameterDescriptor]
    let genericRequirements: [TypeConstraintDescriptor]
    let effectsMutator: _FunctionEffectsMutator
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

            writer.write("init")
            switch failable {
            case .none: break
            case .optional:
                writer.write(.Postfix.questionMark)
            case .forced:
                writer.write(.Postfix.exclamationMark)
            }

            CodeRenderingSupport.renderGenericSignature(genericParameters, to: &writer)
            ParametersListRenderer.render(parameters, into: &writer)

            effectsMutator.write(to: &writer)

            CodeRenderingSupport.renderGenericRequirements(genericRequirements, to: &writer)

            if let body {
                writer.block(body)
            }
        }
    }
}
