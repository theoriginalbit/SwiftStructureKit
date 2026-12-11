//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct ArrayBuilderTests {
    @Test func `builds empty block`() {
        #expect(makeArray {}.isEmpty)
    }

    @Test func `builds expressions and blocks`() {
        let values = makeArray {
            1
            2
            3
        }

        #expect(values == [1, 2, 3])
    }

    @Test func `builds optional components`() {
        let optionalValue1: Int? = 68
        let optionalValue2: Int? = nil
        let values = makeArray {
            for value in 1...3 {
                value
            }
            optionalValue1
            optionalValue2
        }

        #expect(values == [1, 2, 3, 68])
    }

    @Test func `builds if components`() {
        let included = true
        let excluded = false

        let values = makeArray {
            if included {
                1
                2
            }
            if excluded {
                3
            }
            4
        }

        #expect(values == [1, 2, 4])
    }

    @Test func `builds either branch`() {
        let condition = false

        let values = makeArray {
            if condition {
                1
            } else {
                2
                3
            }
        }

        #expect(values == [2, 3])
    }

    @Test func `builds array components`() {
        let values = makeArray {
            for value in 1...3 {
                value
                value * 10
            }
        }

        #expect(values == [1, 10, 2, 20, 3, 30])
    }

    @Test func `builds allows void function calls`() {
        var printCalled = false
        func print() {
            printCalled = true
        }
        let values = makeArray {
            1
            print()
            2
        }

        #expect(values == [1, 2])
        #expect(printCalled)
    }

    private func makeArray(
        @ArrayBuilder<Int> _ content: () -> [Int]
    ) -> [Int] {
        content()
    }
}
