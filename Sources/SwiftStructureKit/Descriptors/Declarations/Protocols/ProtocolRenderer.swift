//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ProtocolRenderer {
    static func render(_ descriptor: ProtocolDescriptor, to writer: inout CodeWriter) {
        CodeRenderingSupport.renderTypeDeclaration(
            comment: descriptor.comment,
            accessModifier: descriptor.accessModifier,
            attributes: descriptor.attributes,
            typeKeyword: "protocol",
            identifier: descriptor.identifier,
            genericParameters: descriptor.genericParameters,
            genericRequirements: descriptor.genericRequirements,
            conformances: descriptor.conformances,
            to: &writer
        ) { writer in
            writer.writeSeparated(descriptor.members, render(_:to:))
        }
    }

    private static func render(_ member: ProtocolMemberDescriptor, to writer: inout CodeWriter) {
        switch member {
        case let .associatedtype(descriptor):
            render(descriptor, to: &writer)

        case let .typealias(descriptor):
            TypealiasRenderer.render(descriptor.descriptor, to: &writer)

        case let .property(descriptor):
            render(descriptor, to: &writer)

        case let .function(descriptor):
            descriptor.render(to: &writer)

        case let .initializer(descriptor):
            InitializerRenderer.renderSignature(descriptor, to: &writer)

        case let .subscript(descriptor):
            SubscriptRenderer.renderSignature(descriptor, to: &writer)
        }
    }

    private static func render(_ descriptor: ProtocolAssociatedtypeDescriptor, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            writer.write("associatedtype")
            writer.write(SwiftIdentifier.sanitized(descriptor.name))
            switch descriptor.kind {
            case .none:
                break

            case let .conformsTo(conformingType):
                writer.write(.Postfix.colon)
                writer.write(CodeRenderingSupport.renderedComposition(conformingType))

            case let .defaultType(assignedType):
                writer.write(.assign)
                writer.write(CodeRenderingSupport.renderedType(assignedType))
            }
        }
    }

    private static func render(_ property: ProtocolPropertyDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(property.comment, to: &writer)
        AttributeRenderer.render(property.attributes, to: &writer)

        writer.writeLine { writer in
            writer.write("var")
            writer.write(SwiftIdentifier.sanitized(property.identifier))
            writer.write(.Postfix.colon)
            writer.write(CodeRenderingSupport.renderedType(property.type))
            writer.write(.leftBrace)
            switch property.accessorSpecifier {
            case .get: writer.write("get")
            case .getSet: writer.write("get set")
            case .borrow: writer.write("borrow")
            case .borrowMutate: writer.write("borrow mutate")
            }
            writer.write(.rightBrace)
        }
    }
}
