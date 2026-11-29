//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// Describes a Swift expression that can be rendered as source code.
///
///	## Where is if without an else?
///
/// Unlike ``StatementDescriptor`` the plain `if(_:)` case is defined but marked unavailable as it would
/// result in invalid Swift source.
///
/// Instead use ``ifElse(_:)`` to create `if`/`else` expressions and `if`/`else if`/`else` chains.
/// There is also the ``if(_:_:)`` convenience to begin the chain with result builder syntax. The chains will
/// always end in an ``IfElseExpressionDescriptor`` compatible with ``ifElse(_:)``.
public indirect enum ExpressionDescriptor: Sendable {
    /// A literal expression.
    case literal(LiteralDescriptor)

    /// A type identifier.
    case identifier(TypeIdentifier)

    /// A source expression rendered without modification.
    case raw(String)

    /// A function call.
    case functionCall(FunctionCallDescriptor)

    /// A member access expression.
    ///
    /// For example: `foo.bar` or `.bar`.
    case memberAccess(MemberAccessDescriptor)

    /// An inout expression, which provides a reference to a variable.
    ///
    /// For example, `&foo` passes a reference to the `foo` variable.
    case inOut(ExpressionDescriptor)

    /// A forced value expression.
    ///
    /// For example in `foo!`, the supplied expression is `foo`.
    case forcedValue(ExpressionDescriptor)

    /// An optional chaining expression.
    ///
    /// For example, in `foo?`, the supplied expression `foo`.
    case optionalChaining(ExpressionDescriptor)

    /// A tuple expression.
    case tuple(TupleExpressionDescriptor)

    /// A nil-coalescing expression: `lhs ?? rhs`.
    ///
    /// - Note: No automatic detection to add parentheses based on precedence group has been
    /// 		implemented. Use ``parenthesized(_:)`` to add explicit grouping.
    case nilCoalescing(NilCoalescingDescriptor)

    /// A parenthesised expression.
    ///
    /// For example, `(expression)`.
    case parenthesized(ExpressionDescriptor)

    /// An `if` expression without an `else` branch.
    ///
    /// This case is unavailable because Swift requires `if` expressions to have
    /// an `else` branch. Use ``ifElse(_:)`` for a conditional expression.
    @available(*, unavailable, message: "If must have an unconditional 'else' to be used as an expression")
    case `if`(IfExpressionDescriptor)

    /// An `if`/`else` expression, including `if`/`else if`/`else` chains.
    ///
    /// For example:
    ///
    /// ```swift
    /// let value = if isPositive {
    ///     1
    /// } else {
    ///     0
    /// }
    /// ```
    ///
    /// or:
    ///
    /// ```swift
    /// let value = if isPositive {
    ///     1
    /// } else if isMultipleOf2 {
    ///     0
    /// } else {
    ///     -1
    /// }
    /// ```
    ///
    ///
    /// Use ``StatementDescriptor`` when you want an `if` statement rather than
    /// an expression.
    case ifElse(IfElseExpressionDescriptor)

    /// A throwing expression.
    case `try`(TryDescriptor)

    /// Awaits the result of an asynchronous expression.
    ///
    /// - Parameter expression: The asynchronous expression to evaluate.
    case `await`(ExpressionDescriptor)

    /// A type-casting expression. `is type` or `as type` (including `as?` and `as!`).
    case typeCast(TypeCastingOperatorDescriptor)

    /// A postfix-self expression. e.g. `expression.self` or `Expression.self`
    case postfixSelf(ExpressionDescriptor)

    /// A subscript access expression. e.g. `foo[0]` or `bar[fizz: "buzz"]`.
    case `subscript`(FunctionCallDescriptor)
}

public extension ExpressionDescriptor {
    /// A postfix-self for the current expression. e.g. `expression.self` or `Expression.self`
    var postfixSelf: Self {
        .postfixSelf(self)
    }
}

public extension StatementDescriptor {
    /// Awaits the result of an asynchronous expression.
    ///
    /// - Parameter expression: The asynchronous expression to evaluate.
    static func `await`(_ expression: ExpressionDescriptor) -> Self {
        .expression(.await(expression))
    }
}

extension ArrayBuilder<StatementDescriptor> {
    public static func buildExpression(_ expression: ExpressionDescriptor) -> Result {
        [.expression(expression)]
    }
}
