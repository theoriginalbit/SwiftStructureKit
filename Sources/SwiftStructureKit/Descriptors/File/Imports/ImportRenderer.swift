//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ImportRenderer {
    static func render(_ descriptor: ImportDescriptor, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            var seenAttributes: Set<AttributeDescriptor> = []
            for attribute in descriptor.attributes {
                if seenAttributes.contains(attribute) { continue }
                seenAttributes.insert(attribute)
                AttributeRenderer.render(attribute, to: &writer)
            }

            if let accessModifier = descriptor.accessModifier {
                writer.write(CodeRenderingSupport.renderedAccessModifier(accessModifier))
            }

            writer.write("import")

            switch descriptor.kind {
            case .none:
                break
            case .class:
                writer.write("class")
            case .enum:
                writer.write("enum")
            case .function:
                writer.write("func")
            case .protocol:
                writer.write("protocol")
            case .struct:
                writer.write("struct")
            case .typealias:
                writer.write("typealias")
            case .var:
                writer.write("var")
            case .let:
                writer.write("let")
            }

            writer.write(descriptor.moduleName)
            if let submodule = descriptor.submodule {
                writer.write(.period)
                writer.write(submodule)
            }
        }
    }
}
