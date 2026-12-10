//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
import Foundation
@testable import SwiftStructureKit
import SwiftStructureKitTestSupport

@Suite(.tags(.renderer)) struct CodeWriterTests {
    @Test("Test all major functions of the writer")
    func wholeContract() throws {
        var writer = CodeWriter(indentUsing: .spaces(4))

        writer.writeLine("import Foundation")
        writer.writeBlankLine()

        writer.writeLine { writer in
            writer.write("public")
            writer.write("func")
            writer.write("hello")
            writer.write(.leftParen)
            writer.write(.rightParen)
            writer.block { writer in
                writer.indented(to: 4) { writer in
                    writer.writeLine(#"print("Hello, world 1!")"#)
                }

                writer.writeLine("print(\"Hello, world 2!\")")
                writer.writeBlankLine()

                writer.writeLine { writer in
                    writer.write("func")
                    writer.write("hello")
                    writer.write(.leftParen)
                    writer.write(.rightParen)
                    writer.block { writer in
                        writer.writeLine("print(\"Hello, world 3!\")")
                        writer.writeLine("#if DEBUG", indent: false)
                        writer.writeLine("Only needed\nin debug", prefix: "// ")
                        writer.writeLine("print(\"Hello, world 4!\")")
                        writer.writeLine("#endif", indent: false)
                        writer.writeLine("print(\"Hello, world 5!\")")
                        writer.writeLine { writer in
                            writer.write("let")
                            writer.write("closure")
                            writer.write(.assign)
                            writer.write("{\n    print(\"Hello, world 6!\")\n}")
                        }
                        writer.writeLine(#"""
                        print("Hello, world 7!")
                        print("Hello, world 8!")
                        """#)
                    }
                }
            }
        }

        let actual = writer.rendered()
        expectRendered(
            actual,
            equals: try Fixtures.url("CodeFileWriterTests_contract")
        )
    }

    // MARK: - Indents

    @Test("indent: false skips indentation even when indent level > 0")
    func skipsIndentationWhenRequested() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { file in
            file.writeLine("no indent", indent: false)
        }
        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "no indent\n")
    }

    @Test("indented(_:) restores the previous indent level after the closure returns")
    func indentedRestoresLevel() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { file in
            file.writeLine("inner")
        }
        writer.writeLine("outer")
        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "  inner\nouter\n")
    }

    @Test("indented(to:) sets an absolute level and restores the previous one afterward")
    func indentedToAbsoluteLevel() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { file in            // level 1
            file.indented(to: 3) { inner in  // level 3
                inner.writeLine("deep")
            }
            file.writeLine("back to one")    // should be level 1 again, not 3
        }
        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "      deep\n  back to one\n")
    }

    @Test("Nested indented(_:) calls accumulate indent level")
    func nestedIndentedAccumulates() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { outer in
            outer.indented { inner in
                inner.writeLine("nested")
            }
        }
        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "    nested\n")
    }

    // MARK: - Multiline strings

    @Test("A string with newlines gets indentation re-applied on each embedded line")
    func newlineContentIndentsEachLine() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { file in
            file.writeLine("line one\nline two")
        }
        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "  line one\n  line two\n")
    }

    @Test("A multi-line string gets indentation re-applied on each embedded line")
    func multilineContentIndentsEachLine() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { file in
            file.writeLine("""
            line one
            line two
            """)
        }
        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "  line one\n  line two\n")
    }

    @Test("Tab indentation beyond the prebuilt run remains complete and restores afterward")
    func indentationBeyondPrebuiltTabRun() {
        var writer = CodeWriter(indentUsing: .tabs)
        writer.indented(to: 65) { file in
            file.writeLine("deep")
        }
        writer.writeLine("outer")

        let output = String(decoding: writer.rendered(), as: UTF8.self)
        let lines = output.split(separator: "\n", omittingEmptySubsequences: false)
        #expect(lines.first == Substring(String(repeating: "\t", count: 65) + "deep"))
        #expect(lines.dropLast().last == "outer")
    }

    @Test("Empty physical lines trim trailing prefix whitespace")
    func emptyLineTrimsPrefixWhitespace() {
        var writer = CodeWriter(indentUsing: .spaces(2))
        writer.indented { file in
            file.writeLine("", prefix: "//  ")
            file.writeLine("")
        }

        expectRendered(String(decoding: writer.rendered(), as: UTF8.self), equals: "  //\n\n")
    }
}
