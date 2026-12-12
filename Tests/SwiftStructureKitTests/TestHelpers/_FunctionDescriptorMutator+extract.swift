//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

@testable import SwiftStructureKit

extension _FunctionDescriptorMutator {
    func extract<T: _FunctionDescriptorMutator>(_ type: T.Type) -> T? {
        if self is T {
            return self as? T
        }
        if let list = self as? _FunctionDescriptorMutatorsList {
            for mutator in list.mutators {
                if let result = mutator.extract(type) {
                    return result
                }
            }
        }
        return nil
    }
}
