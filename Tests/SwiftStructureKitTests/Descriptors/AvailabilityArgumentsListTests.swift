//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct AvailabilityArgumentsListTests {
    @Test func `shorthand applies platform versions correctly and includes wildcard`() {
        let expected: [AvailabilityArgumentDescriptor] = [
            .iOS(13), .macOS(14), .macCatalyst(15), .watchOS(10), .tvOS(17), .visionOS(1), .wildcard,
        ]

        #expect(AvailabilityArgumentsList(iOS: 13, macOS: 14, macCatalyst: 15, watchOS: 10, tvOS: 17, visionOS: 1).elements == expected)
        #expect(AvailabilityArgumentsList(macOS: 14, iOS: 13, macCatalyst: 15, watchOS: 10, tvOS: 17, visionOS: 1).elements == expected)
        #expect(AvailabilityArgumentsList(macCatalyst: 15, iOS: 13, macOS: 14, watchOS: 10, tvOS: 17, visionOS: 1).elements == expected)
        #expect(AvailabilityArgumentsList(watchOS: 10, iOS: 13, macOS: 14, macCatalyst: 15, tvOS: 17, visionOS: 1).elements == expected)
        #expect(AvailabilityArgumentsList(tvOS: 17, iOS: 13, macOS: 14, macCatalyst: 15, watchOS: 10, visionOS: 1).elements == expected)
        #expect(AvailabilityArgumentsList(visionOS: 1, iOS: 13, macOS: 14, macCatalyst: 15, watchOS: 10, tvOS: 17).elements == expected)
        #expect(AvailabilityArgumentsList(macOS: 14).elements == [.macOS(14), .wildcard])
    }

    @Test func `builder correctly applies branches`() {
        // Technically branches are implicitly tested by the test above, but this is just an explicit
        // test to fail if anything breaks it

        let includeMacOS = true
        let includeVisionOS = false
        let platforms = AvailabilityArgumentsList {
            .iOS(17)
            if includeMacOS {
                .macOS(14)
            }
            if includeVisionOS {
                .visionOS(1)
            } else {
                .tvOS(17)
            }
        }

        #expect(platforms.elements == [.iOS(17), .macOS(14), .tvOS(17)])
    }
}
