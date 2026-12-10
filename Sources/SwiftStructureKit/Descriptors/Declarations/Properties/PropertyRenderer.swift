//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum PropertyRenderer {
    static func render(_ property: PropertyDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.render(property.comment, to: &writer)
        AttributeRenderer.render(property.attributes, to: &writer)

        switch property.kind {
        case let .stored(kind, defaultValue, observers):
            writer.writeLine { writer in
                renderDeclarationPrefix(property, to: &writer)
                writer.write(kind == .var ? "var" : "let")
                writer.write(SwiftIdentifier.sanitized(property.identifier))
                writer.write(.Postfix.colon)
                writer.write(CodeRenderingSupport.renderedType(property.type))
                if let defaultValue {
                    writer.write(.assign)
                    ExpressionRenderer.render(defaultValue, to: &writer)
                }
                if !observers.isEmpty {
                    writer.block { writer in
                        render(observers, to: &writer)
                    }
                }
            }

        case let .computed(getter, setter):
            writer.writeLine { writer in
                renderDeclarationPrefix(property, to: &writer)
                writer.write("var")
                writer.write(SwiftIdentifier.sanitized(property.identifier))
                writer.write(.Postfix.colon)
                writer.write(CodeRenderingSupport.renderedType(property.type))
                writer.block { writer in
                    render(getter, hasSetter: setter != nil, to: &writer)
                    if let setter {
                        render(setter, to: &writer)
                    }
                }
            }
        }
    }

    private static func renderDeclarationPrefix(_ property: PropertyDescriptor, to writer: inout CodeWriter) {
        if let accessModifier = property.accessModifier {
            writer.write(CodeRenderingSupport.renderedAccessModifier(accessModifier))
        }
        if property.isStatic {
            writer.write("static")
        }
    }

    private static func render(_ getter: PropertyAccessorDescriptor.Getter, hasSetter: Bool, to writer: inout CodeWriter) {
        let requiresExplicitGetBlock = hasSetter || getter.effects.hasEffects
        guard requiresExplicitGetBlock else {
            StatementRenderer.render(getter.body.statements, to: &writer)
            return
        }

        writer.writeLine { writer in
            writer.write("get")
            if getter.effects.hasEffects {
                writer.write(CodeRenderingSupport.renderedEffects(getter.effects))
            }
            writer.block(getter.body)
        }
    }

    private static func render(_ setter: PropertyAccessorDescriptor.Setter, to writer: inout CodeWriter) {
        writer.writeLine { writer in
            renderAccessorName("set", parameterName: setter.parameterName, to: &writer)
            writer.block(setter.body)
        }
    }

    private static func render(_ observers: [PropertyAccessorDescriptor.Observer], to writer: inout CodeWriter) {
        for observer in observers {
            writer.writeLine { writer in
                switch observer.kind {
                case let .willSet(parameterName):
                    renderAccessorName("willSet", parameterName: parameterName, to: &writer)
                case let .didSet(parameterName):
                    renderAccessorName("didSet", parameterName: parameterName, to: &writer)
                }
                writer.block(observer.body)
            }
        }
    }

    private static func renderAccessorName(
        _ name: String,
        parameterName: String?,
        to writer: inout CodeWriter,
    ) {
        writer.write(name)
        if let parameterName {
            writer.write(.leftParen)
            writer.write(SwiftIdentifier.sanitized(parameterName))
            writer.write(.rightParen)
        }
    }
}
