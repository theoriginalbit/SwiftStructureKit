//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

@testable import SwiftStructureKit

extension _RendererMutator {
    func extract<Mutator>(_ type: Mutator.Type) -> Mutator? where Mutator: _RendererMutator<Scope> {
        if self is Mutator {
            return self as? Mutator
        }
        if let list = self as? _RendererMutatorList<Scope> {
            for mutator in list.mutators {
                if let result = mutator.extract(type) {
                    return result
                }
            }
        }
        return nil
    }
}
