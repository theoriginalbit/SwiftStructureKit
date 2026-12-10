//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _NonisolatedKeywordMutator {}

extension _NonisolatedKeywordMutator: _FunctionDescriptorMutator {
    func write(to writer: inout CodeWriter) {
        writer.write("nonisolated")
    }
}
