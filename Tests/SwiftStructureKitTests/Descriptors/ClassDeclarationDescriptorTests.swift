//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct ClassDeclarationDescriptorTests {
    @Test func declarationDescriptorConvenienceConstruction() throws {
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

    @Test func declarationDescriptorConvenienceConstructionWithBuilder() throws {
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

    @Test func classInitializerCompatibilityWithNonClassAccessModifier() {
        let accessModifier: AccessModifierDescriptor = .public
        let fromBaseAccess = ClassInitializerDescriptor(accessModifier: accessModifier)
        #expect(fromBaseAccess.accessModifier == .public)
    }

    @Test func classInitializerCompatibilityWithNonClassInitializerDescriptor() {
        let initializer = InitializerDescriptor(
            accessModifier: .private,
            failable: .optional,
            parameters: [.init("value", type: .int)]
        )
        let converted = ClassInitializerDescriptor(from: initializer)
        #expect(converted.accessModifier == .private)
        #expect(converted.inheritance == nil)
        #expect(!converted.isConvenience)
        #expect(converted.failable == .optional)
        #expect(converted.parameters.count == 1)
    }
}
