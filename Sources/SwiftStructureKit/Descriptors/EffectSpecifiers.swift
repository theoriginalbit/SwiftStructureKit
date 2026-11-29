//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

public protocol ThrowingSpecifierDescriptor: Hashable, Sendable {}

/// The throwing behavior available to closures and property getters.
public enum ThrowingSpecifier: ThrowingSpecifierDescriptor {
    /// Throws a specific error type (`throws(MyError)`).
    case typed(TypeReference)
}

public extension ThrowingSpecifier {
    /// Can throw an error (`throws`).
    static var `throws`: Self {
        .typed(.any(.error))
    }
}

/// The throwing behavior available to function declarations.
public enum FunctionThrowingSpecifier: ThrowingSpecifierDescriptor {
    /// A function that rethrows errors thrown by its closure parameters (`rethrows`).
    case `rethrows`

    /// A function that throws a specific error type (`throws(MyError)`).
    case typed(TypeReference)
}

public extension FunctionThrowingSpecifier {
    /// A function that can throw an error (`throws`).
    static var `throws`: Self {
        .typed(.any(.error))
    }
}

/// The asynchronous and throwing behavior of a declaration or type.
public struct EffectSpecifiers<Throwing: ThrowingSpecifierDescriptor>: Hashable, Sendable {
    /// Whether the operation is asynchronous (`async`).
    public let isAsync: Bool

    /// The throwing behavior, if any.
    public let throwingSpecifier: Throwing?

    /// Whether there are any effect specifiers present.
    public var hasEffects: Bool {
        isAsync || throwingSpecifier != nil
    }

    /// Creates effect specifiers.
    ///
    /// - Parameters:
    ///   - isAsync: Whether the operation is asynchronous.
    ///   - throwingSpecifier: The throwing behavior.
    public init(isAsync: Bool = false, throwingSpecifier: Throwing? = nil) {
        self.isAsync = isAsync
        self.throwingSpecifier = throwingSpecifier
    }
}

public extension EffectSpecifiers {
    /// No effect specifiers.
    static var none: Self { Self() }

    /// An `async` effect specifier without a throwing specifier.
    static var async: Self { Self(isAsync: true) }
}

public extension EffectSpecifiers where Throwing == ThrowingSpecifier {
    /// A `throws` effect specifier without an async specifier.
    static var `throws`: Self { Self(throwingSpecifier: .throws) }

    /// An `async throws` effect specifier.
    static var asyncThrows: Self { Self(isAsync: true, throwingSpecifier: .throws) }

    /// An effect specifier that declares throws a specific error type (`throws(MyError)`) without an async specifier.
    static func `throws`(_ type: TypeReference) -> Self { Self(throwingSpecifier: .typed(type)) }
}

public extension EffectSpecifiers where Throwing == FunctionThrowingSpecifier {
    /// A `throws` effect specifier without an async specifier.
    static var `throws`: Self { Self(throwingSpecifier: .throws) }

    /// A `rethrows` effect specifier without an async specifier.
    static var `rethrows`: Self { Self(throwingSpecifier: .rethrows) }

    /// An `async throws` effect specifier.
    static var asyncThrows: Self { Self(isAsync: true, throwingSpecifier: .throws) }

    /// An `async rethrows` effect specifier.
    static var asyncRethrows: Self { Self(isAsync: true, throwingSpecifier: .rethrows) }

    /// An effect specifier that declares throws a specific error type (`throws(MyError)`) without an async specifier.
    static func `throws`(_ type: TypeReference) -> Self { Self(throwingSpecifier: .typed(type)) }
}
