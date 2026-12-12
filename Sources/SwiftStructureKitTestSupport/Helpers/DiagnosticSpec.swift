//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import SwiftStructureKit
import Testing

public struct DiagnosticSpec {
    let line: Int?
    let column: Int?
    let expected: [DiagnosticMessageSpec]
    let sourceLocation: SourceLocation

    public init(
        line: Int? = nil,
        column: Int? = nil,
        severity: String,
        message: String,
        sourceLocation: SourceLocation = #_sourceLocation,
    ) {
        self.line = line
        self.column = column
        self.expected = [DiagnosticMessageSpec(severity: severity, message: message)]
        self.sourceLocation = sourceLocation
    }

    public init(
        line: Int? = nil,
        column: Int? = nil,
        anyOf expected: [DiagnosticMessageSpec],
        sourceLocation: SourceLocation = #_sourceLocation,
    ) {
        self.line = line
        self.column = column
        self.expected = expected
        self.sourceLocation = sourceLocation
    }

    public init(
        line: Int? = nil,
        column: Int? = nil,
        @ArrayBuilder<DiagnosticMessageSpec> expected: () -> [DiagnosticMessageSpec],
        sourceLocation: SourceLocation = #_sourceLocation,
    ) {
        self.line = line
        self.column = column
        self.expected = expected()
        self.sourceLocation = sourceLocation
    }

    func matchesLocation(_ diagnostic: CompilationDiagnostic) -> Bool {
        if let line, diagnostic.line != line {
            return false
        }
        if let column, diagnostic.column != column {
            return false
        }
        return true
    }

    var summary: String {
        "\(self): " + expected.map(String.init(describing:)).joined(separator: "; ")
    }

    func summary(with message: DiagnosticMessageSpec) -> String {
        "\(self) \(message)"
    }
}

extension DiagnosticSpec: CustomStringConvertible {
    public var description: String {
        switch (line, column) {
        case let (line?, column?): "line \(line), column \(column)"
        case let (line?, nil):     "line \(line)"
        case let (nil, column?):   "column \(column)"
        case (nil, nil):           "any location"
        }
    }
}

public struct DiagnosticMessageSpec: CustomStringConvertible {
    let message: String
    let severity: String
    let declarationLocation: SourceLocation

    public var description: String {
        "\(severity): \(message)"
    }

    public init(severity: String, message: String, declarationLocation: SourceLocation = #_sourceLocation) {
        self.message = message
        self.severity = severity
        self.declarationLocation = declarationLocation
    }

    func matches(_ diagnostic: CompilationDiagnostic) -> Bool {
        diagnostic.severity == severity && diagnostic.message.contains(message)
    }
}
