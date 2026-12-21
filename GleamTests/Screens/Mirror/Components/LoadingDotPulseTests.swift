import Foundation
import Testing
@testable import Gleam

struct LoadingDotPulseTests {
    @Test func eachDotBreathesOverTime() throws {
        let period = 2 * .pi / LoadingDotPulse.speed
        let samples = stride(from: 0.0, through: period, by: period / 40).map {
            LoadingDotPulse.scale(index: 0, of: 6, time: $0, converge: 0)
        }
        #expect(try #require(samples.max()) > 1)
        #expect(try #require(samples.min()) < 1)
    }

    @Test func dotsPulseOutOfPhaseSoTheRingWaves() {
        let scales = (0..<6).map {
            LoadingDotPulse.scale(index: $0, of: 6, time: 0.4, converge: 0)
        }
        #expect(Set(scales.map { ($0 * 10_000).rounded() }).count > 1)
    }

    @Test func theRingBurstsFromOnePointAndGathersBackIntoOne() {
        #expect(abs(LoadingRingSpread.scale(intro: 0, gather: 0)) < 0.000_1)
        #expect(abs(LoadingRingSpread.scale(intro: 1, gather: 0) - 1) < 0.000_1)
        #expect(abs(LoadingRingSpread.scale(intro: 1, gather: 1)) < 0.000_1)

        for intro in stride(from: 0.0, through: 1, by: 0.05) {
            for gather in stride(from: 0.0, through: 1, by: 0.05) {
                #expect(LoadingRingSpread.scale(intro: intro, gather: gather) >= 0)
            }
        }
    }

    @Test func theMergedDotTightensBeforeItSwells() throws {
        let scales = stride(from: 0.0, through: 1, by: 0.05).map(LoadingCharge.scale)
        let tightest = try #require(scales.min())
        #expect(scales.first == 1)
        #expect(tightest > 0 && tightest < 1)
        #expect(LoadingCharge.scale(progress: 1) > 1)
        #expect(LoadingCharge.scale(progress: 1.5) == LoadingCharge.scale(progress: 1))
    }

    @Test func thePictureLeavesTheDotSlowlyThenFillsTheMirror() {
        #expect(LoadingCharge.expansion(progress: -1) == 0)
        #expect(LoadingCharge.expansion(progress: 1) == 1)

        let steps = stride(from: 0.0, through: 1, by: 0.1).map(LoadingCharge.expansion)
        #expect(zip(steps, steps.dropFirst()).allSatisfy { $0 < $1 })
        #expect(steps[1] - steps[0] < steps[2] - steps[1])
    }

    @Test func convergeSilencesThePulse() {
        for time in stride(from: 0.0, through: 2.0, by: 0.25) {
            #expect(LoadingDotPulse.scale(index: 2, of: 6, time: time, converge: 1) == 1)
        }
    }

    @Test func pulseStaysWithinItsAmplitudeSoDotsNeverVanishInTheThreshold() {
        for index in 0..<6 {
            for time in stride(from: 0.0, through: 3.0, by: 0.05) {
                let scale = LoadingDotPulse.scale(index: index, of: 6, time: time, converge: 0)
                #expect(scale >= 1 - LoadingDotPulse.amplitude)
                #expect(scale <= 1 + LoadingDotPulse.amplitude)
            }
        }
    }
}
