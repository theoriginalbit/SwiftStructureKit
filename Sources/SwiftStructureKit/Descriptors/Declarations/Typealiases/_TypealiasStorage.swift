//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _TypealiasStorage: Sendable {
    let comment: DocCommentDescriptor?
    let attributes: [AttributeDescriptor]
    let accessModifier: AccessModifierDescriptor?
    let identifier: String // TODO: replace with _Identifier
    let genericParameters: [GenericParameterDescriptor]
    let assignedType: TypeComposition

    func render(to writer: inout CodeWriter) {
        CommentRenderer.render(comment, to: &writer)

        AttributeRenderer.render(attributes, to: &writer)

        writer.writeLine { writer in
            if let mutator = _AccessModifierMutator(accessModifier) {
                mutator.write(to: &writer)
            }
            writer.write("typealias")
            writer.write(SwiftIdentifier.sanitized(identifier))
            CodeRenderingSupport.renderGenericSignature(genericParameters, to: &writer)
            writer.write(.assign)
            writer.write(CodeRenderingSupport.renderedComposition(assignedType))
        }
    }
}
