//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Foundation
import enum SwiftStructureKit.ArrayBuilder
import Testing

final class LockedBuffer: @unchecked Sendable {
    private let lock = NSLock()
    private var data = Data()
    func append(_ d: Data) { lock.lock(); data.append(d); lock.unlock() }
    var string: String { lock.lock(); defer { lock.unlock() }; return String(decoding: data, as: UTF8.self) }
}

enum CompilerTest {
    static func compile(
        _ sources: some Collection<URL>,
        flags: [String],
    ) throws -> String {
        let process = Process()
        let output = Pipe()
        let error = Pipe()

        process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        process.arguments = _swiftCArguments(
            flags: flags,
            buildDir: _buildDir(),
            filePaths: sources.map { $0.path() }
        )
        process.standardOutput = output
        process.standardError = error

        try process.run()

        let data = output.fileHandleForReading.readDataToEndOfFile()
        let errorData = error.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else {
            return String(decoding: errorData, as: UTF8.self)
        }

        return String(decoding: data, as: UTF8.self)
    }

    static func assert(
        diagnostics specs: [DiagnosticSpec],
        sourceLocation: SourceLocation,
        _ compilerWork: () throws -> String,
    ) throws {
        let result = try compilerWork()
        var diagnostics = _parse(result)

        for spec in specs {
            for expectation in spec.expected {
                if let index = diagnostics.firstIndex(where: { spec.matchesLocation($0) && expectation.matches($0) }) {
                    diagnostics.remove(at: index)
                } else {
                    Issue.record("Spec was not satisfied.", sourceLocation: expectation.declarationLocation)
                }
            }
        }
        var diagnosticsWithoutSpec: [CompilationDiagnostic] = []
        for diagnostic in diagnostics {
            if let issueLocation = specs.first(where: { $0.matchesLocation(diagnostic) })?.sourceLocation {
                Issue.record("\(diagnostic)", sourceLocation: issueLocation)
            } else {
                diagnosticsWithoutSpec.append(diagnostic)
            }
        }
        if !diagnosticsWithoutSpec.isEmpty {
            Issue.record(
                    """
                    Compilation failed with diagnostics not spec'd

                    \(diagnosticsWithoutSpec.map(String.init(describing:)).joined(separator: "\n"))
                    """,
                    sourceLocation: sourceLocation
            )
        }
    }

    private static func _buildDir() -> String {
        // cannot use Bundle.module otherwise the code being compiled cannot import the SwiftStructureKit module
        return Bundle(for: BundleLocator.self).bundleURL.deletingLastPathComponent().path()
    }

    @ArrayBuilder<String>
    private static func _swiftCArguments(flags: [String], buildDir: String, filePaths: [String]) -> [String] {
        "swiftc"
        "-typecheck"
        "-diagnostic-style"
        "llvm"
        flags
        "-I"
        buildDir
        "-I"
        buildDir + "/Modules"
        filePaths
    }

    private static func _parse(_ output: String) -> [CompilationDiagnostic] {
        let pattern = #/(.+\.swift):(\d+):(\d+): (error|warning|note): (.+)/#
        return output.split(separator: "\n").compactMap { line in
            guard let match = line.firstMatch(of: pattern),
                  let line = Int(match.2), let column = Int(match.3)
            else { return nil }
            return CompilationDiagnostic(line: line, column: column, severity: String(match.4), message: String(match.5))
        }
    }
}

private final class BundleLocator {}

struct CompilationDiagnostic {
    let line: Int
    let column: Int
    let severity: String
    let message: String
}

extension CompilationDiagnostic: CustomStringConvertible {
    var description: String {
        "\(line):\(column):\(severity): \(message)"
    }
}
