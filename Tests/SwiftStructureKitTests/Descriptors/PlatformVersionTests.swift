//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct PlatformVersionTests {
    private static let validStringInputs = [("17", "17"), ("17.2", "17.2"), ("17.2.1", "17.2.1")]
    @Test(arguments: validStringInputs) func `parsing from string passes`(input: String, expected: String) throws {
        #expect(try #require(PlatformVersion(parsing: input)).value == expected)
    }

    private static let invalidStringInputs = ["", ".", "1..2", "1.2.3.4", "-1", "1.beta"]
    @Test(arguments: invalidStringInputs) func `parsing from invalid string fails`(input: String) {
        #expect(PlatformVersion(parsing: input) == nil)
    }

    @Test func `creating from integer`() {
        // init(major:)
        #expect(PlatformVersion(17).value == "17")

        // init(major:minor:)
        #expect(PlatformVersion(17, 2).value == "17.2")

        // init(major:minor:patch:)
        #expect(PlatformVersion(17, 12, 195).value == "17.12.195")

        // ExpressibleByIntegerLiteral
        #expect((17 as PlatformVersion).value == "17")
    }

    @Test func `creating from float`() {
        // ExpressibleByFloatLiteral
        #expect((17.2 as PlatformVersion).value == "17.2")

        #expect((17.272 as PlatformVersion).value == "17.272")
    }
}
