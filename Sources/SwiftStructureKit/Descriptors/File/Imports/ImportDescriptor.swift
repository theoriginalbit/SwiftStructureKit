//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

/// An import statement in a Swift source file.
public struct ImportDescriptor: Sendable {
    /// The kind of declaration being imported, when the import is kind-qualified.
    public enum Kind: Sendable {
        /// A class declaration, as in `import class Module.Type`.
        case `class`

        /// An enum declaration, as in `import enum Module.Type`.
        case `enum`

        /// A function declaration, as in `import func Module.function`.
        case function

        /// A protocol declaration, as in `import protocol Module.Protocol`.
        case `protocol`

        /// A struct declaration, as in `import struct Module.Type`.
        case `struct`

        /// A typealias declaration, as in `import typealias Module.Name`.
        case `typealias`

        /// A variable, as in `import var Module.VARIABLE`
        case `var`

        /// A variable, as in `import let Module.VARIABLE`
        case `let`
    }

    /// The module being imported.
    public let moduleName: String

    /// An optional submodule or symbol within the module.
    public let submodule: String?

    /// The access level specified for the import, if any.
    public let accessModifier: AccessModifierDescriptor?

    /// Attributes attached to the import, such as `@_exported` or `@testable`.
    public let attributes: [AttributeDescriptor]

    /// The imported declaration kind, if this is a kind-qualified import.
    public let kind: Kind?

    /// Creates an import descriptor.
    ///
    /// - Parameters:
    ///   - moduleName: The module to import.
    ///   - submodule: An optional submodule or symbol within the module.
    ///   - accessModifier: An optional access level modifier for the import.
    ///   - attributes: Attributes attached to the import.
    ///   - kind: An optional declaration kind for a kind-qualified import.
    public init(
        _ moduleName: String,
        submodule: String? = nil,
        accessModifier: AccessModifierDescriptor? = nil,
        attributes: [AttributeDescriptor] = [],
        kind: Kind? = nil,
    ) {
        self.moduleName = moduleName
        self.submodule = submodule
        self.accessModifier = accessModifier
        self.attributes = attributes
        self.kind = kind
    }
}

extension ImportDescriptor: Renderable {
    public func render(to writer: inout CodeWriter) {
        writer.writeLine { writer in
            var seenAttributes: Set<AttributeDescriptor> = []
            for attribute in attributes {
                if seenAttributes.contains(attribute) { continue }
                seenAttributes.insert(attribute)
                AttributeRenderer.render(attribute, to: &writer)
            }

            if let mutator = _AccessModifierMutator(accessModifier) {
                mutator.write(to: &writer)
            }

            writer.write("import")

            switch kind {
            case .none:
                break
            case .class:
                writer.write("class")
            case .enum:
                writer.write("enum")
            case .function:
                writer.write("func")
            case .protocol:
                writer.write("protocol")
            case .struct:
                writer.write("struct")
            case .typealias:
                writer.write("typealias")
            case .var:
                writer.write("var")
            case .let:
                writer.write("let")
            }

            writer.write(moduleName)
            if let submodule {
                writer.write(.period)
                writer.write(submodule)
            }
        }
    }
}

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

public extension ArrayBuilder<TopLevelDeclarationDescriptor> {
    static func buildExpression(_ expression: ImportDescriptor) -> [T] {
        [.import(expression)]
    }
}
