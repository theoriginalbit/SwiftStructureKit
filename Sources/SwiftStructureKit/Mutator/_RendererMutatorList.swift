//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

struct _RendererMutatorList<Scope>: _RendererMutator<Scope> {
    let mutators: [any _RendererMutator<Scope>]

    init(_ mutators: [any _RendererMutator<Scope>]) {
        self.mutators = mutators
    }

    init(@ArrayBuilder<any _RendererMutator<Scope>> _ mutators: () -> [any _RendererMutator<Scope>]) {
        self.mutators = mutators()
    }

    func write(to writer: inout CodeWriter) {
        for mutator in mutators {
            mutator.write(to: &writer)
        }
    }
}
