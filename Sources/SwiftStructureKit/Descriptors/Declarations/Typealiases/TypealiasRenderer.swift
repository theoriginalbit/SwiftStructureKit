//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum TypealiasRenderer {
    static func render(_ descriptor: TypealiasDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(descriptor.comment, to: &writer)
        AttributeRenderer.render(descriptor.attributes, to: &writer)
        writer.writeLine { writer in
            if let accessModifier = descriptor.accessModifier {
                writer.write(CodeRenderingSupport.renderedAccessModifier(accessModifier))
            }
            writer.write("typealias")
            writer.write(SwiftIdentifier.sanitized(descriptor.name))
            CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &writer)
            writer.write(.assign)
            writer.write(CodeRenderingSupport.renderedComposition(descriptor.assignedType))
        }
    }
}
