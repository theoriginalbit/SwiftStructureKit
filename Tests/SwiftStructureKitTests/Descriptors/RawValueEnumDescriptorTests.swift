//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct RawValueEnumDescriptorTests {
    @Test func `raw-value enums insert their raw type conformance when absent`() {
        let descriptor = RawValueEnumDescriptor<String>("Method", conformances: [.sendable]) {
            RawValueEnumCaseDescriptor("get", rawValue: .string("GET"))
        }
        #expect(descriptor.conformances == [.string, .sendable])
        #expect(descriptor.cases.count == 1)
    }

    @Test func `raw-value enums hoist raw type conformance when present in incorrect position`() {
        let descriptor = RawValueEnumDescriptor<String>("Method", conformances: [.sendable, .string]) {
            RawValueEnumCaseDescriptor("get", rawValue: .string("GET"))
        }
        #expect(descriptor.conformances == [.string, .sendable])
        #expect(descriptor.cases.count == 1)
    }

    @Test func `raw-value enums do not insert their raw type conformance when present`() {
        let descriptor = RawValueEnumDescriptor<String>("Method", conformances: [.string, .sendable]) {
            RawValueEnumCaseDescriptor("get", rawValue: .string("GET"))
        }
        #expect(descriptor.conformances == [.string, .sendable])
        #expect(descriptor.cases.count == 1)
    }
}
