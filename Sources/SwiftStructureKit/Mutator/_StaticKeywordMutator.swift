//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _StaticKeywordMutator {}

extension _StaticKeywordMutator: _FunctionDescriptorMutator {
    func write(to writer: inout LineWriter) {
        writer.token("static")
    }
}
