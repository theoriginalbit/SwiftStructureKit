//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.renderer)) struct AvailabilityArgumentsListRendererTests {
    private static let arguments: [AvailabilityArgumentDescriptor] = [
        .platform(.macOS),
        .platform(.iOS, 17),
        .iOS(17), .macOS(14), .macCatalyst(17), .watchOS(10), .tvOS(17), .visionOS(1),
        .iOSApplicationExtension(17), .macOSApplicationExtension(14),
        .macCatalystApplicationExtension(17), .watchOSApplicationExtension(10),
        .tvOSApplicationExtension(17), .visionOSApplicationExtension(1),
        .wildcard, .unavailable, .noasync, .deprecated,
        .introduced(1), .deprecated(2), .obsoleted(3), .message("Use a replacement"), .renamed("replacement"),
    ]
    private static let expected = [
        "macOS", "iOS 17", "iOS 17", "macOS 14", "macCatalyst 17", "watchOS 10", "tvOS 17", "visionOS 1",
        "iOSApplicationExtension 17", "macOSApplicationExtension 14", "macCatalystApplicationExtension 17",
        "watchOSApplicationExtension 10", "tvOSApplicationExtension 17", "visionOSApplicationExtension 1",
        "*", "unavailable", "noasync", "deprecated", "introduced: 1", "deprecated: 2", "obsoleted: 3",
        #"message: "Use a replacement""#, #"renamed: "replacement""#,
    ]

    @Test(arguments: zip(arguments, expected)) func `availability argument conveniences render each supported form`(
        argument: AvailabilityArgumentDescriptor,
        expected: String,
    ) {
        let output = TokenWriter.render { writer in
            AvailabilityArgumentsListRenderer.render(argument, to: &writer)
        }
        #expect(output == expected)
    }

    @Test func `approximately typical line outputs in defined order`() {
        let lineOutput = RenderTest.renderLine { writer in
            AvailabilityArgumentsListRenderer.render(
                AvailabilityArgumentsList(
                    .platform(.macOS),
                    .platform(.iOS, 17),
                    .wildcard,
                    .unavailable,
                    .introduced(1),
                    .message("Use a replacement")
                ),
                to: &writer
            )
        }
        #expect(lineOutput == """
            macOS, iOS 17, *, unavailable, introduced: 1, message: "Use a replacement"
            """)
    }
}
