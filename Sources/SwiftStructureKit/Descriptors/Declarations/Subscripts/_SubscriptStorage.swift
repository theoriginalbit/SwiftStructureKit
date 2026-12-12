//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _SubscriptStorage: Sendable {
    /// The compiler does not allow a setter if the getter has effects, so in both implementation
    /// and signature kinds it is either a setter code block, or an effects mutator.
    enum DeclarationKind: Sendable {
        case implementation(
            getter: CodeBlockDescriptor,
            _ effectsOrSetter: Either<CodeBlockDescriptor, _FunctionEffectsMutator>?,
        )

        case signature(
            _ effectsOrSetter: Either<Bool, _FunctionEffectsMutator>?,
        )
    }
    let comment: DocCommentDescriptor?
    let attributes: [AttributeDescriptor]
    let modifiersMutator: (any _RendererMutator<DeclarationModifierScope>)?
    let parameters: ParametersList
    let genericParameters: [GenericParameterDescriptor]
    let genericRequirements: [TypeConstraintDescriptor]
    let returns: TypeReference?
    let kind: DeclarationKind

    func render(to writer: inout CodeWriter) {
        CommentRenderer.renderDocComment(comment, with: parameters, to: &writer)

        writer.writeLine { writer in
            for attribute in attributes {
                AttributeRenderer.render(attribute, to: &writer)
            }

            if let modifiersMutator {
                modifiersMutator.write(to: &writer)
            }
            writer.write("subscript")

            CodeRenderingSupport.renderGenericSignature(genericParameters, to: &writer)
            ParametersListRenderer.render(parameters, into: &writer)

            if let returns {
                writer.write(.arrow)
                writer.write(CodeRenderingSupport.renderedType(returns))
            }

            CodeRenderingSupport.renderGenericRequirements(genericRequirements, to: &writer)

            switch kind {
            case let .implementation(getter, effectsOrSetter):
                if let effectsOrSetter {
                    switch effectsOrSetter {
                    case let .left(setter):
                        writer.block { writer in
                            writer.writeLine { writer in
                                writer.write("get")
                                writer.block(getter)
                            }
                            writer.writeLine { writer in
                                writer.write("set")
                                writer.block(setter)
                            }
                        }
                    case let .right(effects):
                        // only add the explicit get block if there are effects, otherwise
                        // render as a regular function syntax
                        if effects.hasEffects {
                            writer.block { writer in
                                writer.writeLine { writer in
                                    writer.write("get")
                                    effects.write(to: &writer)
                                    writer.block(getter)
                                }
                            }
                        } else {
                            writer.block(getter)
                        }
                    }
                } else {
                    writer.block(getter)
                }
            case let .signature(effectsOrSetter):
                writer.write(.leftBrace)
                writer.write("get")
                switch effectsOrSetter {
                case .none, .left(false): break
                case .left(true):
                    writer.write("set")
                case let .right(effects):
                    effects.write(to: &writer)
                }
                writer.write(.rightBrace)
            }
        }
    }
}

extension Either<CodeBlockDescriptor, _FunctionEffectsMutator> {
    var hasEffects: Bool {
        guard case let .right(mutator) = self else {
            return false
        }
        return mutator.hasEffects
    }

    static func setter(_ descriptor: CodeBlockDescriptor) -> Self {
        .left(descriptor)
    }

    static func effects(_ effects: EffectSpecifiers<FunctionThrowingSpecifier>) -> Self {
        .right(_FunctionEffectsMutator(effects))
    }

    static func effects(_ effects: EffectSpecifiers<ThrowingSpecifier>) -> Self {
        .right(_FunctionEffectsMutator(effects))
    }
}

extension Either<Bool, _FunctionEffectsMutator> {
    var hasEffects: Bool {
        guard case let .right(mutator) = self else {
            return false
        }
        return mutator.hasEffects
    }

    static func setter(_ hasSetter: Bool) -> Self {
        .left(hasSetter)
    }

    static func effects(_ effects: EffectSpecifiers<FunctionThrowingSpecifier>) -> Self {
        .right(_FunctionEffectsMutator(effects))
    }

    static func effects(_ effects: EffectSpecifiers<ThrowingSpecifier>) -> Self {
        .right(_FunctionEffectsMutator(effects))
    }
}
