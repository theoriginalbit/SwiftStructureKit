//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ActorRenderer {
    static func render(_ descriptor: ActorDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(descriptor.comment, to: &writer)
        AttributeRenderer.render(descriptor.attributes, to: &writer)

        writer.writeLine { writer in
            if let accessModifier = descriptor.accessModifier {
                writer.write(CodeRenderingSupport.renderedAccessModifier(accessModifier))
            }
            writer.write("final")
            writer.write("actor")
            writer.write(CodeRenderingSupport.renderedType(
                .identifier([descriptor.identifier]) // pass as components to avoid splitting by '.' and let the sanitizer replace
            ))
            CodeRenderingSupport.renderGenericSignature(descriptor.genericParameters, to: &writer)

            if !descriptor.conformances.isEmpty {
                writer.write(.Postfix.colon)
                let conformances = descriptor.conformances.removingDuplicates()
                writer.write(CodeRenderingSupport.renderedTypesList(conformances))
            }

            CodeRenderingSupport.renderGenericRequirements(descriptor.genericRequirements, to: &writer)
            writer.block { writer in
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
            descriptor.render(to: &writer)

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
