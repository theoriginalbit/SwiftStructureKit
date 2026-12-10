//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum ParametersListRenderer {
    static func render(_ parametersList: ParametersList, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            render(parametersList, into: &writer)
        }
    }

    static func render(_ parametersList: ParametersList, into writer: inout CodeWriter) {
        writer.write(.leftParen)
        var iterator = parametersList.elements.makeIterator()
        if let first = iterator.next() {
            render(first, into: &writer)
            while let next = iterator.next() {
                writer.write(.comma)
                render(next, into: &writer)
            }
        }
        writer.write(.rightParen)
    }

    private static func render(_ parameter: ParameterDescriptor, into writer: inout CodeWriter) {
        for attribute in parameter.attributes {
            AttributeRenderer.render(attribute, to: &writer)
        }
        if let label = parameter.label, label != parameter.identifier {
            writer.write(SwiftIdentifier.sanitized(label, position: .argumentLabel))
        }
        writer.write(SwiftIdentifier.sanitized(parameter.identifier))
        writer.write(.Postfix.colon)

        let type = CodeRenderingSupport.renderedType(parameter.type)
        switch parameter.kind {
        case .none:
            writer.write(type)
        case .inout:
            writer.write("inout")
            writer.write(type)
        case .variadic:
            writer.write(type)
            writer.write(.period)
            writer.write(.period)
            writer.write(.period)
        }

        if let defaultValue = parameter.defaultValue {
            writer.write(.assign)
            ExpressionRenderer.render(defaultValue, to: &writer)
        }
    }
}
