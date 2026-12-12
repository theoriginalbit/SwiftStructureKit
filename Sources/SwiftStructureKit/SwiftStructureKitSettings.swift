//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Synchronization

/// Global configuration for SwiftStructureKit.
///
/// Settings are thread-safe and can be changed at any time:
/// ```swift
/// SwiftStructureKitSettings.Diagnostics.loggingEnabled = false
/// SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = true
/// ```
///
/// ## Scoping changes
///
/// Use ``isolated(_:)`` to change settings for a bounded piece of work, for example
/// a unit tests, without affecting anything else that reads the same settings.
public enum SwiftStructureKitSettings {
    /// Settings that control StructureKit's diagnostic output.
    public enum Diagnostics {
        /// Whether StructureKit emits a warning log output when it has had to automatically
        /// correct an issue as per the ``SwiftStructureKitSettings/AutoCorrection``
        /// settings.
        ///
        /// Defaults to `true`.
        public static var warnOnAutoCorrection: Bool {
            get { _storage.state.withLock { $0.warnOnAutoCorrection } }
            set { _storage.state.withLock { $0.warnOnAutoCorrection = newValue } }
        }
    }

    /// Settings that control how StructureKit repairs input that results in code that would not compile.
    public enum AutoCorrection {
        /// Instructs StructureKit to automatically correct descriptors which would result in
        /// a compiler error in the generated code.
        ///
        /// For example, a class function is marked as `open` and `final` simultaneously would
        /// have the following compiler output:
        /// ```swift
        /// open class Example {
        ///     open final func performWork() {
        ///     ˄    ˄
        ///     │    ╰─ error: instance method cannot be declared both 'final' and 'open'
        ///     ╰─ error: only classes and overridable class members can be declared 'open'; use 'public'
        ///     }
        /// }
        /// ```
        /// In this scenario StructureKit can autocorrect by downgrading `open` → `public` thus
        /// retaining intent of the declaration while reducing effort on the consumer.
        ///
        /// Defaults to `true`.
        public static var autoCorrectForCompilerErrors: Bool {
            get { _storage.state.withLock { $0.autoCorrectForCompilerErrors } }
            set { _storage.state.withLock { $0.autoCorrectForCompilerErrors = newValue } }
        }
    }

    // MARK: - Storage and Testability

    struct State: Sendable {
        var warnOnAutoCorrection = true
        var autoCorrectForCompilerErrors = true
    }

    final class Storage: Sendable {
        let state: Mutex<State>
        init(_ state: State = State()) { self.state = Mutex(state) }
    }

    @TaskLocal static var _storage = Storage()

    /// Runs `operation` with its own copy of the current settings.
    ///
    /// The copy starts with the values in effect when `isolated(_:)` is called. Changes made
    /// inside `operation` apply only to `operation` and to child tasks it creates; they are
    /// discarded when it returns.
    ///
    /// ```swift
    /// await SwiftStructureKitSettings.isolated {
    ///     SwiftStructureKitSettings.AutoCorrection.autoCorrectForCompilerErrors = false
    ///     // ... generate code with autocorrection disabled
    /// }
    /// // autoCorrectForCompilerErrors is back to its previous value here.
    /// ```
    ///
    /// - Important: Detached tasks (`Task.detached`) don't inherit the scope and see the global settings instead.
    /// - Parameter operation: The work to run with isolated settings.
    /// - Returns: The value returned by `operation`.
    public static func isolated<R>(
        _ operation: () async throws -> R
    ) async rethrows -> R {
        let copy = Storage(_storage.state.withLock { $0 })
        return try await $_storage.withValue(copy, operation: operation)
    }
}
