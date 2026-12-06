//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ActorRenderer {
    static func render(_ descriptor: ActorDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(descriptor.comment, to: &writer)
        AttributeRenderer.render(descriptor.attributes, to: &writer)

        writer.writeLine { line in
            if let accessModifier = descriptor.accessModifier {
                line.token(CodeRenderingSupport.renderedAccessModifier(accessModifier))
            }
            line.token("final")
            line.token("actor")
            line.token(CodeRenderingSupport.renderedType(
                .identifier([descriptor.identifier]) // pass as components to avoid splitting by '.' and let the sanitizer replace
            ))
            CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &line)

            if !descriptor.conformances.isEmpty {
                line.punctuation(.Postfix.colon)
                let conformances = descriptor.conformances.removingDuplicates()
                line.token(CodeRenderingSupport.renderedTypesList(conformances))
            }

            CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &line)
            line.block { writer in
                render(descriptor.members, to: &writer)
            }
        }
    }

    private static func render(_ declarations: [ActorDeclarationDescriptor], to writer: inout CodeWriter) {
        writer.writeSeparated(declarations, render(_:to:))
    }

    private static func render(_ member: ActorDeclarationDescriptor, to writer: inout CodeWriter) {
        switch member {
        case let .actor(descriptor):
            ActorRenderer.render(descriptor, to: &writer)

        case let .class(descriptor):
            ClassRenderer.render(descriptor, to: &writer)

        case let .enum(descriptor):
            EnumRenderer.render(descriptor, to: &writer)

        case let .deinitializer(descriptor):
            DeinitializerRenderer.render(descriptor, to: &writer)

        case let .function(descriptor):
            ActorFunctionRenderer.render(descriptor, to: &writer)

        case let .initializer(descriptor):
            InitializerRenderer.render(descriptor, to: &writer)

        case let .mark(descriptor):
            CommentRenderer.render(descriptor, to: &writer)

        case let .property(descriptor):
            PropertyRenderer.render(descriptor, to: &writer)

        case let .protocol(descriptor):
            ProtocolRenderer.render(descriptor, to: &writer)

        case let .struct(descriptor):
            StructRenderer.render(descriptor, to: &writer)

        case let .subscript(descriptor):
            SubscriptRenderer.render(descriptor, to: &writer)

        case let .typealias(descriptor):
            TypealiasRenderer.render(descriptor, to: &writer)
        }
    }
}
