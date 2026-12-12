//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

public extension ImportDescriptor {
    static var foundation: Self { Self("Foundation") }

    static func foundation(
        _ submodule: String? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        kind: Kind? = nil,
    ) -> Self {
        Self(
            "Foundation",
            submodule: submodule,
            accessModifier: accessModifier,
            attributes: attributes,
            kind: kind
        )
    }

    static var uiKit: Self { Self("UIKit") }

    static func uiKit(
        _ submodule: String? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        kind: Kind? = nil,
    ) -> Self {
        Self(
            "UIKit",
            submodule: submodule,
            accessModifier: accessModifier,
            attributes: attributes,
            kind: kind
        )
    }

    static var appKit: Self { Self("AppKit") }

    static func appKit(
        _ submodule: String? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        kind: Kind? = nil,
    ) -> Self {
        Self(
            "AppKit",
            submodule: submodule,
            accessModifier: accessModifier,
            attributes: attributes,
            kind: kind
        )
    }
}
