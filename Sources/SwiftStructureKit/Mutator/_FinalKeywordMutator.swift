//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FinalKeywordMutator {}

extension _FinalKeywordMutator: _FunctionDescriptorMutator {
    func write(to writer: inout CodeWriter) {
        writer.write("final")
    }
}
