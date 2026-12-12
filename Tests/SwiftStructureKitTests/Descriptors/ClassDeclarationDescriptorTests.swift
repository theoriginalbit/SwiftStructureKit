//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct ClassDeclarationDescriptorTests {
    @Test func `declaration descriptor convenience construction`() throws {
        let descriptor = DeclarationDescriptor.deinitializer(
            comment: "This is a comment",
            body: CodeBlockDescriptor {
                StatementDescriptor.comment("...")
            }
        )

        guard case let .deinitializer(descriptor) = descriptor else {
            Issue.record("Did not built deinitializer \(descriptor)")
            return
        }
        #expect(descriptor.comment?.value == "This is a comment")
        #expect(descriptor.body.statements.count == 1)
        let first = try #require(descriptor.body.statements.first)
        guard case let .comment(comment) = first else {
            Issue.record("Invalid statement \(first) in \(descriptor.body.statements)")
            return
        }
        #expect(comment.value == "...")
    }

    @Test func `declaration descriptor convenience construction with builder`() throws {
        let descriptor = DeclarationDescriptor.deinitializer(comment: "This is a comment") {
                StatementDescriptor.comment("...")
            }

        guard case let .deinitializer(descriptor) = descriptor else {
            Issue.record("Did not built deinitializer \(descriptor)")
            return
        }
        #expect(descriptor.comment?.value == "This is a comment")
        #expect(descriptor.body.statements.count == 1)
        let first = try #require(descriptor.body.statements.first)
        guard case let .comment(comment) = first else {
            Issue.record("Invalid statement \(first) in \(descriptor.body.statements)")
            return
        }
        #expect(comment.value == "...")
    }

    @Test func `class initializer compatibility with non class access modifier`() throws {
        let accessModifier: AccessModifierDescriptor = .public
        let standardInit = InitializerDescriptor(accessModifier: accessModifier)
        let classInit = ClassInitializerDescriptor(standardInit)
        print()
        let mutator = try #require(classInit.storage.modifiersMutator?.extract(_AccessModifierMutator.self))
        #expect(mutator.accessModifier == .public)
    }

    @Test func `class initializer compatibility with non class initializer descriptor`() throws {
        let initializer = InitializerDescriptor(
            accessModifier: .private,
            failable: .optional,
            parameters: [.init("value", type: .int)]
        )
        let classInit = ClassInitializerDescriptor(initializer)
        let accessModifierMutator = try #require(classInit.storage.modifiersMutator?.extract(_AccessModifierMutator.self))
        #expect(accessModifierMutator.accessModifier == .private)
        #expect(classInit.storage.modifiersMutator?.extract(_ClassInitializerInheritanceMutator.self) == nil)
        #expect(classInit.storage.modifiersMutator?.extract(_ConvenienceModifierMutator.self) == nil)
        #expect(classInit.storage.failable == .optional)
        #expect(classInit.storage.parameters.count == 1)
    }
}
