//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum FunctionRenderer {
    static func render(_ function: FunctionDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(function.signature.comment, with: function.signature.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(function.signature, to: &line)
            line.block(function.body)
        }
    }

    static func renderSignature(_ signature: FunctionSignatureDescriptor, to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(signature.comment, with: signature.parameters, to: &writer)

        writer.writeLine { line in
            renderSignature(signature, to: &line)
            if case .subscript = signature.kind {
                line.punctuation(.leftBrace)
                line.token("get")
                line.punctuation(.rightBrace)
            }
        }
    }

    private static func renderSignature(_ signature: FunctionSignatureDescriptor, to line: inout LineWriter) {
        for attribute in signature.attributes {
            AttributeRenderer.render(attribute, to: &line)
        }

        if let accessModifier = signature.accessModifier {
            line.token(CodeRenderingSupport.renderedAccessModifier(accessModifier))
        }

        switch signature.kind {
        case let .function(name, _, isStatic):
            if isStatic {
                line.token("static")
            }
            line.token("func")
            line.token(SwiftIdentifier.sanitized(name))
        case let .subscript(_, isStatic):
            if isStatic {
                line.token("static")
            }
            line.token("subscript")
        }

        CodeRenderingSupport.renderGenericSignature(signature.genericParameters, to: &line)
        ParametersListRenderer.render(signature.parameters, into: &line)

        if signature.effects.hasEffects {
            line.token(CodeRenderingSupport.renderedEffects(signature.effects))
        }

        let returns: TypeReference? = switch signature.kind {
        case let .function(_, returns, _): returns
        case let .subscript(returns, _): returns
        }

        if let returns {
            line.punctuation(.arrow)
            line.token(CodeRenderingSupport.renderedType(returns))
        }

        CodeRenderingSupport.renderGenericRequirements(signature.genericRequirements, to: &line)
    }
}
