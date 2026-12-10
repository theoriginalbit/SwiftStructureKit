//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _OverrideKeywordMutator {}

extension _OverrideKeywordMutator: _FunctionDescriptorMutator {
    func write(to writer: inout LineWriter) {
        writer.token("override")
    }
}
