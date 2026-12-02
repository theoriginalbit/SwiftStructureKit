//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct ClassRendererTests {
    @Test("Render basic empty class") func renderEmptyClass() {
        let descriptor = ClassDescriptor("Simple")
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        class Simple {}
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render with attributes, modifiers, generics, and conformances")
    func renderClassWithMore() {
        let descriptor = ClassDescriptor(
            "WithMore",
            accessModifier: .open,
            attributes: [.mainActor, .available("iOS 17, *")],
            genericParameters: ["T", "U"],
            conformances: [.sendable, .equatable],
        )
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        @MainActor
        @available(iOS 17, *)
        open class WithMore<T, U>: Sendable, Equatable {}
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render generic parameter constraints and where requirements")
    func renderGenericConstraints() {
        let descriptor = ClassDescriptor(
            "F",
            genericParameters: ["T", "N"],
            genericRequirements: [
                TypeConstraintDescriptor("T", conformsTo: .equatable)
            ]
        )
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        class F<T, N> where T: Equatable {}
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render class with doc comment")
    func renderWithDocComment() {
        let descriptor = ClassDescriptor(
            "UserModel",
            comment: """
            A user model.
            
            Replicates the server model.
            """,
            isFinal: true,
        )
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        /// A user model.
        ///
        /// Replicates the server model.
        final class UserModel {}
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render class with members")
    func renderClassWithMembers() {
        let descriptor = ClassDescriptor("User") {
            InitializerDescriptor(
                accessModifier: .public,
                parameters: [.init("id", type: .string)]
            ) {}
            FunctionDescriptor(
                comment: "Gets the identifier.",
                accessModifier: .public,
                name: "getIdentifier",
                returns: .string,
            ) {
                StatementDescriptor.return(.literal(.string("123")))
            }
        }
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        class User {
            public init(id: String) {}
        
            /// Gets the identifier.
            public func getIdentifier() -> String {
                return "123"
            }
        }
        
        """
        expectRendered(output, equals: expected)
    }

    @Test func renderClassWithEmptyDeinit() {
        let descriptor = ClassDescriptor("User") {
            InitializerDescriptor(
                accessModifier: .public,
                parameters: [.init("id", type: .string)]
            ) {}
            DeinitializerDescriptor {}
        }
        let output = RenderTest.render(indentUsing: .tabs) { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        class User {
        	public init(id: String) {}
        
        	deinit {}
        }
        
        """
        expectRendered(output, equals: expected)
    }

    @Test func renderClassWithDeinit() {
        let descriptor = ClassDescriptor("ContentService") {
            DeinitializerDescriptor {
                StatementDescriptor.functionCall(.memberAccess("GlobalRegistry", "unregister")) {
                    Argument(value: .identifier("self"))
                }
            }
        }
        let output = RenderTest.render(indentUsing: .tabs) { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
        class ContentService {
        	deinit {
        		GlobalRegistry.unregister(self)
        	}
        }
        
        """
        expectRendered(output, equals: expected)
    }

    @Test("Render each class access modifier", arguments: [
        (ClassAccessModifierDescriptor.open, "open"),
        (ClassAccessModifierDescriptor.public, "public"),
        (ClassAccessModifierDescriptor.package, "package"),
        (ClassAccessModifierDescriptor.internal, "internal"),
        (ClassAccessModifierDescriptor.fileprivate, "fileprivate"),
        (ClassAccessModifierDescriptor.private, "private"),
    ])
    func renderAccessModifier(accessModifier: ClassAccessModifierDescriptor, expectedModifier: String) {
        let descriptor = ClassDescriptor("Visible", accessModifier: accessModifier)
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            \(expectedModifier) class Visible {}

            """
        expectRendered(output, equals: expected)
    }

    @Test("Sanitize class identifiers", arguments: [
        ("default", "`default`"),
        ("$User", "_dollar_User"),
    ])
    func sanitizeClassIdentifier(identifier: String, expectedIdentifier: String) {
        let descriptor = ClassDescriptor(identifier)
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class \(expectedIdentifier) {}

            """
        expectRendered(output, equals: expected)
    }

    @Test("Remove duplicate class conformances")
    func removeDuplicateConformances() {
        let descriptor = ClassDescriptor("UniqueConformances", conformances: [
            .sendable,
            .equatable,
            .sendable,
        ])
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class UniqueConformances: Sendable, Equatable {}

            """
        expectRendered(output, equals: expected)
    }

    @Test("Render nested class members")
    func renderNestedClassMember() {
        let descriptor = ClassDescriptor("Outer") {
            ClassDescriptor("Inner")
        }
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class Outer {
                class Inner {}
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test func `render function overrides`() {
        let descriptor = ClassDescriptor("User") {
            ClassFunctionDescriptor(
                comment: "Gets the identifier.",
                accessModifier: .public,
                isOverride: true,
                name: "getIdentifier",
                returns: .string,
            ) {
                StatementDescriptor.return(.literal(.string("123")))
            }
        }
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class User {
                /// Gets the identifier.
                public override func getIdentifier() -> String {
                    return "123"
                }
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test func `render class functions`() {
        let descriptor = ClassDescriptor("User") {
            ClassFunctionDescriptor(
                accessModifier: .open,
                staticModifier: .class,
                name: "getCurrentUser",
                returns: .identifier("User"),
            ) {
                ExpressionDescriptor.functionCall("fatalError", ArgumentsList())
            }
        }
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class User {
                open class func getCurrentUser() -> User {
                    fatalError()
                }
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test func `render final function overrides`() {
        let descriptor = ClassDescriptor("User") {
            ClassFunctionDescriptor(
                comment: "Gets the identifier.",
                accessModifier: .public,
                isFinal: true,
                name: "getIdentifier",
                returns: .string,
            ) {
                StatementDescriptor.return(.literal(.string("123")))
            }
        }
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class User {
                /// Gets the identifier.
                public final func getIdentifier() -> String {
                    return "123"
                }
            }

            """
        expectRendered(output, equals: expected)
    }

    @Test func `render final function override`() {
        let descriptor = ClassDescriptor("User") {
            ClassFunctionDescriptor(
                comment: "Gets the identifier.",
                accessModifier: .public,
                isFinal: true,
                isOverride: true,
                name: "getIdentifier",
                returns: .string,
            ) {
                StatementDescriptor.return(.literal(.string("123")))
            }
        }
        let output = RenderTest.render { writer in
            ClassRenderer.render(descriptor, to: &writer)
        }
        let expected = """
            class User {
                /// Gets the identifier.
                public final override func getIdentifier() -> String {
                    return "123"
                }
            }

            """
        expectRendered(output, equals: expected)
    }
}
