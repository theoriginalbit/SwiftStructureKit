//
// Copyright © 2026 SwiftStructureKit. All rights reserved.
//

import Foundation
import Testing
@testable import SwiftStructureKit

@Suite(.tags(.declaration)) struct EffectSpecifiersTests {
    static let emptyFunctionEffectsArguments = [
        EffectSpecifiers<FunctionThrowingSpecifier>(),
        EffectSpecifiers<FunctionThrowingSpecifier>.none
    ]

    @Test(arguments: Self.emptyFunctionEffectsArguments) func `empty function effects`(effects: EffectSpecifiers<FunctionThrowingSpecifier>) {
        #expect(effects.hasEffects == false)
    }

    static let nonemptyFunctionEffectsArguments = [
        EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true),
        EffectSpecifiers<FunctionThrowingSpecifier>(throwingSpecifier: .throws),
        EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws),
        EffectSpecifiers<FunctionThrowingSpecifier>(throwingSpecifier: .rethrows),
        EffectSpecifiers<FunctionThrowingSpecifier>(isAsync: true, throwingSpecifier: .rethrows),
        EffectSpecifiers<FunctionThrowingSpecifier>.throws(.identifier("ReadError"))
    ]

    @Test(arguments: Self.nonemptyFunctionEffectsArguments) func `nonempty function effects`(effects: EffectSpecifiers<FunctionThrowingSpecifier>) {
        #expect(effects.hasEffects == true)
    }

    static let emptyClosureAndPropertyEffectsArguments = [
        EffectSpecifiers<ThrowingSpecifier>(),
        EffectSpecifiers<ThrowingSpecifier>.none
    ]

    @Test(arguments: Self.emptyClosureAndPropertyEffectsArguments) func `empty closure and property effects`(effects: EffectSpecifiers<ThrowingSpecifier>) {
        #expect(effects.hasEffects == false)
    }

    static let nonemptyClosureAndPropertyEffectsArguments = [
        EffectSpecifiers<ThrowingSpecifier>(isAsync: true),
        EffectSpecifiers<ThrowingSpecifier>(throwingSpecifier: .throws),
        EffectSpecifiers<ThrowingSpecifier>(isAsync: true, throwingSpecifier: .throws),
        EffectSpecifiers<ThrowingSpecifier>.throws(.identifier("ReadError"))
    ]

    @Test(arguments: Self.nonemptyClosureAndPropertyEffectsArguments) func `nonempty closure and property effects`(effects: EffectSpecifiers<ThrowingSpecifier>) {
        #expect(effects.hasEffects == true)
    }

    @Test func `throws renders as any error typed throws`() {
        let output = CodeRenderingSupport.renderedThrowingSpecifier(ThrowingSpecifier.throws)
        let fnOutput = CodeRenderingSupport.renderedThrowingSpecifier(FunctionThrowingSpecifier.throws)
        #expect(output == "throws(any Error)")
        #expect(fnOutput == "throws(any Error)")
    }
}
