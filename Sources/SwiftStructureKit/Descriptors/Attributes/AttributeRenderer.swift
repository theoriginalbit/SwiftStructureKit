//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum AttributeRenderer {
    static func render(_ attribute: AttributeDescriptor, to writer: inout CodeWriter) {
        writer.write(.Prefix.at)
        writer.write(attribute.name)
        var iterator = attribute.arguments.makeIterator()
        if let first = iterator.next() {
            writer.write(.leftParen)
            writer.write(first)
            while let next = iterator.next() {
                writer.write(.comma)
                writer.write(next)
            }
            writer.write(.rightParen)
        }
    }

    static func render(_ attributes: [AttributeDescriptor], to writer: inout CodeWriter) {
        for attribute in attributes {
            writer.writeLine { writer in
                render(attribute, to: &writer)
            }
        }
    }

    static func render(_ attribute: AttributeDescriptor, to writer: inout TokenWriter) {
        writer.write(.Prefix.at)
        writer.write(attribute.name)
        var iterator = attribute.arguments.makeIterator()
        if let first = iterator.next() {
            writer.write(.leftParen)
            writer.write(first)
            while let next = iterator.next() {
                writer.write(.comma)
                writer.write(next)
            }
            writer.write(.rightParen)
        }
    }
}
