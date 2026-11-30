//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

public indirect enum PlatformName: Hashable, Sendable {
    case iOS
    case macOS
    case macCatalyst
    case watchOS
    case tvOS
    case visionOS
    case applicationExtension(PlatformName)
}
