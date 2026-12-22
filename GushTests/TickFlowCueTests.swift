import Foundation
import Testing
@testable import Gush

/** Records what the tick flow would play, and when, instead of playing it. */
@MainActor
private final class Recorder: FeedbackOutput {
    var now = 0.0
    var sounds: [(t: Double, name: String, volume: Double, rate: Double)] = []
    var haptics: [(t: Double, cue: HapticCue)] = []

    func play(_ sound: String, volume: Double, rate: Double) { sounds.append((now, sound, volume, rate)) }
    func loop(_ key: String, sound: String, on: Bool, volume: Double, rate: Double) {}
    func haptic(_ cue: HapticCue) { haptics.append((now, cue)) }
    func rumble(_ level: (intensity: Float, sharpness: Float)?) {}
    func silence() {}
}

private func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-9) -> Bool { abs(a - b) <= tolerance }

@MainActor
struct TickFlowCueTests {
    // MARK: The beats

    @Test func sealBeatsMatchTheAndroidFlow() {
        #expect(near(Flow.shut, 0.50))
        #expect(near(Flow.lock, 0.70))
        #expect(near(Flow.locked, 0.92))
        #expect(near(Flow.zoom, 1.22))
        #expect(near(Flow.zoomed, 2.52))
        #expect(near(Flow.clockIn, 2.57))
        #expect(near(Flow.clockFull, 3.47))
        #expect(near(Flow.drainStart, 5.47))
        #expect(near(Flow.words, 2.32))
        #expect(near(Flow.glintStart, 3.72))
    }

    @Test func theClockSticksOnTwoHoursThenDropsToOneFiftyNine() {
        #expect(Flow.clockText(since: Flow.clockFull) == "2h 00m")
        #expect(Flow.clockText(since: Flow.drainStart - 0.01) == "2h 00m")
        #expect(Flow.clockText(since: Flow.drainStart + 0.01) == "1h 59m")
        #expect(Flow.clockText(since: Flow.drainStart + 61) == "1h 58m")
    }

    @Test func continueUnlocksOnTheFirstCountdownTick() {
        let flow = TickFlowModel(output: Recorder())
        while flow.since + 0.05 < Flow.drainStart { flow.tick(0.05) }
        #expect(Flow.clockText(since: flow.since) == "2h 00m")
        #expect(!flow.canContinue)

        flow.tick(Flow.drainStart - flow.since)
        #expect(Flow.button == Flow.drainStart)
        #expect(Flow.clockText(since: flow.since) == "1h 59m")
        #expect(flow.canContinue)
    }

    // MARK: The seal's cues

    @Test func sealSoundsSitOnTheirBeats() {
        let sounds = SealCues.sounds
        #expect(sounds.first { $0.sound == "sfx_seal_slam" }.map { near($0.t, Flow.shut) && $0.volume == 1 } == true)
        #expect(sounds.first { $0.sound == "sfx_seal_lock" }.map { near($0.t, Flow.locked) && $0.volume == 0.9 } == true)
        #expect(sounds.first { $0.sound == "sfx_seal_settle" }.map { near($0.t, Flow.zoom) && near($0.rate, 1) } == true)
        // silent while the halves rush in, and once the chest has come to rest
        #expect(!sounds.contains { $0.t < Flow.shut })
        #expect(!sounds.contains { $0.t > Flow.zoom })
    }

    @Test func sealHapticsSitOnTheirBeats() {
        let haptics = SealCues.haptics
        #expect(haptics.filter { $0.feel == .heavy }.map(\.t) == [Flow.shut, Flow.locked])
        let rolls = haptics.filter { $0.feel == .texture && $0.t > Flow.zoom && $0.t < Flow.zoomed }
        #expect(rolls.count == 11)
        #expect(haptics.filter { $0.feel == .click }.map(\.t) == [Flow.zoomed])
        #expect(!haptics.contains { $0.t > Flow.zoomed })
        #expect(!haptics.contains { $0.t < Flow.shut })
    }

    @Test func eachSealCueFiresOnceAsPlaybackCrossesIt() {
        let rec = Recorder()
        let seal = SealFeedback(output: rec)
        var t = -0.6
        while t < Flow.drainStart + 2.5 {
            let next = t + 1.0 / 120
            rec.now = next
            seal.onAdvance(t, next)
            t = next
        }
        #expect(rec.sounds.count == SealCues.sounds.count)
        for (fired, cue) in zip(rec.sounds, SealCues.sounds.sorted { $0.t < $1.t }) {
            #expect(fired.name == cue.sound)
            #expect(fired.t >= cue.t && fired.t - cue.t < 1.0 / 120 + 1e-9)
        }
        #expect(rec.haptics.count == SealCues.haptics.count)
    }

    @Test func oneFrameOnlyPlaysItsStrongestHaptic() {
        let rec = Recorder()
        SealFeedback(output: rec).onAdvance(Flow.shut - 0.01, Flow.zoomed + 0.01)
        #expect(rec.haptics.count == 1)
        #expect(rec.haptics.first?.cue.feel == .heavy)
    }

    @Test func goingBackwardsOrStandingStillFiresNothing() {
        let rec = Recorder()
        let seal = SealFeedback(output: rec)
        seal.onAdvance(Flow.shut + 0.1, Flow.shut - 0.1)
        seal.onAdvance(Flow.shut, Flow.shut)
        #expect(rec.sounds.isEmpty && rec.haptics.isEmpty)
    }

    @Test func theBoltStrikesOnceWithItsSoundsAndTwoTaps() {
        let rec = Recorder()
        let bolt = BoltReturn(sealed: Flow.button, tap: ContinueTap(button: CGRect(x: 28, y: 770, width: 346, height: 56), x: 340), output: rec)
        while bolt.t + 1.0 / 60 < BoltBeats.hit { bolt.tick(1.0 / 60) }
        #expect(!bolt.landed)
        while !bolt.finished { bolt.tick(1.0 / 60) }
        #expect(bolt.landed && bolt.chestHome)
        #expect(rec.sounds.map(\.name) == ["sfx_launch", "sfx_plaza_impact", "sfx_sparkle"])
        #expect(rec.haptics.count == 2)
    }

    @Test func holdingContinueFiresOnlyWithEnoughPower() {
        let hold = PowerHold(output: Recorder())
        func holdFor(_ seconds: Double) {
            hold.begin(x: 100)
            for _ in 0..<Int((seconds * 60).rounded()) { hold.tick(1.0 / 60) }
        }
        // a quick tap drains away again
        holdFor(0.1)
        #expect(!hold.release())
        for _ in 0..<60 { hold.tick(1.0 / 60) }
        #expect(hold.charge.power == 0 && hold.refused == nil)
        // a touch the system took away doesn't fire either
        holdFor(0.6)
        hold.cancel()
        #expect(!hold.release())
        // held long, it fills, waits, and fires once
        holdFor(2)
        #expect(hold.charge.power == 1)
        #expect(hold.release())
        hold.begin(x: 100)
        #expect(!hold.release())
    }

    @Test func holdingLongerHitsHarderUpToALimit() {
        let forces = [0.4, 0.8, 1.8, 3.3].map { Charge.after($0).force }
        #expect(zip(forces, forces.dropFirst()).allSatisfy { $0 < $1 })
        #expect(near(Charge.after(3.3).force, Charge.after(20).force, 0.01))
        #expect(ContinueTap(button: .zero, x: 0).charge.force == 1)
    }

    @Test func theBoltAimsAtItsOwnPiece() {
        let bar = CGRect(x: 24, y: 118, width: 354, height: 32)
        #expect(DayBar.piece(0, of: 4, in: bar).minX == bar.minX)
        #expect(near(DayBar.piece(3, of: 4, in: bar).maxX, bar.maxX, 1e-6))
        // past the day's goal, the last piece takes it
        #expect(DayBar.piece(5, of: 4, in: bar) == DayBar.piece(3, of: 4, in: bar))
    }
}
