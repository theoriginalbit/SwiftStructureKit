//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _ConvenienceKeywordMutator {}

extension _ConvenienceKeywordMutator: _FunctionDescriptorMutator {
    func write(to writer: inout CodeWriter) {
        writer.write("convenience")
    }
}
