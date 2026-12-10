//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _FunctionDescriptorMutatorsList: _FunctionDescriptorMutator {
    let mutators: [any _FunctionDescriptorMutator]

    init(_ mutators: [any _FunctionDescriptorMutator]) {
        self.mutators = mutators
    }

    init(@ArrayBuilder<_FunctionDescriptorMutator> _ mutators: () -> [any _FunctionDescriptorMutator]) {
        self.mutators = mutators()
    }

    func write(to writer: inout LineWriter) {
        for mutator in mutators {
            mutator.write(to: &writer)
        }
    }
}
