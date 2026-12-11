//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

enum Either<Left: Sendable, Right: Sendable>: Sendable {
    case left(Left)
    case right(Right)
}
