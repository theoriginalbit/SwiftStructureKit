//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
import SwiftStructureKit

/// A test trait that gives each test its own copy of ``SwiftStructureKitSettings``.
///
/// Any changes a test makes to `SwiftStructureKitSettings` are discarded when the test finishes, so
/// tests that run in parallel can't affect each other or the global settings.
///
/// ```swift
/// @Suite(.isolatedSettings)
/// struct AutoCorrectionTests {
///     @Test func withAutoCorrectionDisabled() {
///         SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = false
///         // ... generate code and assert
///     }
///
///     @Test func defaultsAreUnaffected() {
///         #expect(SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors)
///     }
/// }
/// ```
///
/// Apply it to a single test with `@Test(.isolatedSettings)`, or to a suite to cover the
/// tests it contains.
///
/// - Note: Detached tasks created by a test don't inherit the isolated settings. See
///   ``StructureKitSettings/isolated(_:)``.
public struct IsolatedSettingsTrait: SuiteTrait, TestTrait, TestScoping {
    /// Runs `function` with isolated settings, starting from the values in effect when the scope begins.
    public func provideScope(
        for test: Test,
        testCase: Test.Case?,
        performing function: @concurrent @Sendable () async throws -> Void
    ) async throws {
        try await SwiftStructureKitSettings.isolated {
            try await function()
        }
    }
}

public extension Trait where Self == IsolatedSettingsTrait {
    static var isolatedSettings: Self { Self() }
}
