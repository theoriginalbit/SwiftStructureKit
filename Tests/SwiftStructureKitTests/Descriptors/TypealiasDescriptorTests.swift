//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct TypealiasDescriptorTests {
    @Test func `create typealias descriptor with one assigned type`() {
        let descriptor = TypealiasDescriptor(
            "StringAlias",
            accessModifier: .public,
            assignedType: .string,
        ).storage

        #expect(descriptor.identifier == "StringAlias")
        #expect(descriptor.accessModifier == .public)
        #expect(descriptor.assignedType.types == [.string])
    }

    @Test func `create typealias descriptor with composed assigned types`() {
        let assignedTypes: [TypeReference] = [.sendable, .equatable]
        let descriptor = TypealiasDescriptor(
            "Value",
            assignedType: TypeComposition(assignedTypes),
        ).storage

        #expect(descriptor.identifier == "Value")
        #expect(descriptor.accessModifier == nil)
        #expect(descriptor.assignedType.types == assignedTypes)
    }

    @Test func `create typealias descriptor with generic type`() {
        let genericParameters: [GenericParameterDescriptor] = [
            GenericParameterDescriptor("T", constraint: TypeComposition("Equatable"))
        ]
        let assignedTypes: [TypeReference] = [
            TypeReference.generic("ArrayBuilder", arguments: [
                .identifier("T"),
            ]),
        ]
        let descriptor = TypealiasDescriptor(
            "Value",
            genericParameters: genericParameters,
            assignedType: TypeComposition(assignedTypes),
        ).storage

        #expect(descriptor.identifier == "Value")
        #expect(descriptor.accessModifier == nil)
        #expect(descriptor.genericParameters == genericParameters)
        #expect(descriptor.assignedType.types == assignedTypes)
    }
}
