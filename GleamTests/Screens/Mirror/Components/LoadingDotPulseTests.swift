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

    @Test func theRingGathersSpeedAsItFallsInwardThenLandsSoftly() throws {
        let steps = stride(from: 0.0, through: 1, by: 0.1).map(LoadingCollapse.progress)
        #expect(steps.first == 0)
        #expect(steps.last == 1)

        let gains = zip(steps, steps.dropFirst()).map { $1 - $0 }
        let fastest = try #require(gains.indices.max { gains[$0] < gains[$1] })
        #expect(fastest >= gains.count / 2)
        #expect(risesThenFalls(gains))
        #expect(gains[9] < gains[fastest] / 2)
    }

    @Test func theMergedDotOnlyTightensALittleWhileItHolds() {
        let scales = stride(from: 0.0, through: 1, by: 0.05).map(LoadingCharge.scale)
        #expect(scales.first == 1)
        #expect(zip(scales, scales.dropFirst()).allSatisfy { $0 > $1 })
        #expect(LoadingCharge.scale(progress: 1) > 0.8)
        #expect(LoadingCharge.scale(progress: 1.5) == LoadingCharge.scale(progress: 1))
    }

    @Test func thePictureBuildsFromStillnessExplodesAndSettles() {
        #expect(LoadingCharge.expansion(progress: -1) == 0)
        #expect(LoadingCharge.expansion(progress: 1) == 1)

        let steps = stride(from: 0.0, through: 1, by: 0.05).map(LoadingCharge.expansion)
        let gains = zip(steps, steps.dropFirst()).map { $1 - $0 }
        #expect(gains.allSatisfy { $0 > 0 })
        #expect(risesThenFalls(gains))
        #expect(gains[0] < 0.01)
        #expect(steps[10] > 0.5)
    }

    private func risesThenFalls(_ gains: [Double]) -> Bool {
        guard let peak = gains.indices.max(by: { gains[$0] < gains[$1] }) else { return false }
        let rising = gains[...peak]
        let falling = gains[peak...]
        return zip(rising, rising.dropFirst()).allSatisfy { $0 < $1 }
            && zip(falling, falling.dropFirst()).allSatisfy { $0 > $1 }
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
