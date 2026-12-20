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
        #expect(near(Flow.ringIn, 2.57))
        #expect(near(Flow.ringDone, 3.47))
        #expect(near(Flow.drainStart, 5.47))
        #expect(near(Flow.words, 2.32))
        #expect(near(Flow.body, 3.47))
        #expect(near(Flow.glintStart, 3.72))
    }

    @Test func cloudBeatsMatchTheAndroidFlow() {
        #expect(near(Flow.covered, 2.45))
        #expect(near(Flow.charge, 2.57))
        #expect(near(Flow.compress, 6.57))
        #expect(near(Flow.release, 7.82))
        #expect(near(Flow.launched, 7.94))
        #expect(near(Flow.coin, 6.86))
        #expect(near(Flow.entry, 0.48))
    }

    @Test func coinClockAndItsInverseAgree() {
        // the visible flight takes FLIGHT real seconds, the rest plays at PACE
        #expect(near(Flow.coinTime(Flow.release), Flow.entry))
        #expect(near(Flow.coinTime(Flow.release + Flow.flight), CMTime.impact))
        #expect(near(Flow.coinTime(Flow.release + Flow.flight + 2), CMTime.impact + 2 * CMTime.pace))
        for out in stride(from: Flow.coin, through: Flow.release + 4, by: 0.037) {
            #expect(near(Flow.elapsed(Flow.coinTime(out)), out, 1e-9))
        }
    }

    @Test func theClockSticksOnTwoHoursThenDropsToOneFiftyNine() {
        #expect(Flow.clockText(since: Flow.ringDone) == "2h : 00m")
        #expect(Flow.clockText(since: Flow.drainStart - 0.01) == "2h : 00m")
        #expect(Flow.clockText(since: Flow.drainStart + 0.01) == "1h : 59m")
        #expect(Flow.clockText(since: Flow.drainStart + 61) == "1h : 58m")
    }

    @Test func continueUnlocksOnTheFirstCountdownTick() {
        let flow = TickFlowModel(output: Recorder())
        while flow.since + 0.05 < Flow.drainStart { flow.tick(0.05) }
        #expect(Flow.clockText(since: flow.since) == "2h : 00m")
        flow.continueToCoin()
        #expect(flow.stage == .timing)

        flow.tick(Flow.drainStart - flow.since)
        #expect(Flow.button == Flow.drainStart)
        #expect(Flow.clockText(since: flow.since) == "1h : 59m")
        flow.continueToCoin()
        #expect(flow.stage == .reward)
    }

    // MARK: The seal's cues

    @Test func sealSoundsSitOnTheirBeats() {
        let sounds = SealCues.sounds
        #expect(sounds.first { $0.sound == "sfx_seal_slam" }.map { near($0.t, Flow.shut) && $0.volume == 1 } == true)
        #expect(sounds.first { $0.sound == "sfx_seal_lock" }.map { near($0.t, Flow.locked) && $0.volume == 0.9 } == true)
        #expect(sounds.first { $0.sound == "sfx_seal_settle" }.map { near($0.t, Flow.zoom) && near($0.rate, 1) } == true)
        let winds = sounds.filter { $0.sound == "sfx_seal_wind" && $0.t < Flow.ringDone + 0.001 }
        #expect(winds.count == 21)
        #expect(winds.allSatisfy { $0.t > Flow.ringIn && $0.t < Flow.ringDone })
        #expect(winds.allSatisfy { $0.volume >= 0.45 && $0.volume <= 0.8 && $0.rate >= 0.9 && $0.rate <= 1.35 })
        // each click on a step of the eased roll: click i of 22 lands where easeInOutCubic reaches i/22
        for (i, wind) in winds.enumerated() {
            let k = CM.easeInOutCubic((wind.t - Flow.ringIn) / (Flow.ringDone - Flow.ringIn))
            #expect(near(k, Double(i + 1) / 22, 1e-9))
        }
        let tick = sounds.last!
        #expect(tick.sound == "sfx_seal_wind" && near(tick.t, Flow.drainStart) && tick.volume == 1 && tick.rate == 1.35)
        // silent while the halves rush in, and through the 2-hour hold
        #expect(!sounds.contains { $0.t < Flow.shut })
        #expect(!sounds.contains { $0.t > Flow.ringDone + 0.001 && $0.t < Flow.drainStart })
    }

    @Test func sealHapticsSitOnTheirBeats() {
        let haptics = SealCues.haptics
        #expect(haptics.filter { $0.feel == .heavy }.map(\.t) == [Flow.shut, Flow.locked])
        let rolls = haptics.filter { $0.feel == .texture && $0.t > Flow.zoom && $0.t < Flow.zoomed }
        #expect(rolls.count == 11)
        #expect(haptics.filter { $0.feel == .click }.map(\.t) == [Flow.zoomed, Flow.drainStart])
        #expect(haptics.filter { $0.feel == .texture && $0.t > Flow.ringIn && $0.t < Flow.ringDone }.count == 21)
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
        let coin = CoinSound(output: rec)
        coin.onAdvance(CMTime.coinLand + 0.1, 0)
        #expect(rec.sounds.isEmpty && rec.haptics.isEmpty)
    }

    @Test func scrubbingTheSealLabFiresNothing() {
        let rec = Recorder()
        let lab = SealLabModel(output: rec)
        for to in stride(from: -0.6, through: SealLabModel.end, by: 0.05) { lab.scrub(to: to) }
        lab.scrub(to: 0)
        #expect(rec.sounds.isEmpty && rec.haptics.isEmpty)
    }

    // MARK: The coin's cues

    @Test func podiumSoundsSitOnTheirBeats() {
        let cues = CoinCues.podium.map { "\($0.sound)@\($0.t)/\($0.volume)" }
        #expect(cues == [
            "sfx_plaza_impact@\(CMTime.impact)/0.92",
            "sfx_tumble@\(CMTime.pourEnd + 0.02)/0.7",
            "sfx_clink@\(CMTime.drainEnd)/0.38",
            "sfx_clink@\(CMTime.coinLand)/1.0",
            "sfx_sparkle@\(CMTime.coinLand + 0.1)/0.32",
        ])
        #expect(near(CoinCues.launch.t, Flow.entry) && CoinCues.launch.volume == 0.82)
    }

    @Test func chargeHapticsSitOnTheirBeats() {
        let hits = CoinCues.charging.filter { !$0.train }
        #expect(hits.prefix(4).map(\.t) == [0.45, 0.98, 1.48, 1.95])
        #expect(hits.prefix(4).map(\.feel) == [.texture, .texture, .tick, .tick])
        #expect(hits.contains { near($0.t, Flow.compress) && $0.feel == .heavy })
        #expect(hits.contains { near($0.t, Flow.release) && $0.feel == .pulse && $0.ms == 54 })
        let shaft = hits.filter { $0.t > Flow.release }
        #expect(shaft.map(\.feel) == [.click, .tick, .tick, .texture])
        #expect(zip(shaft.map(\.t), [0.17, 0.34, 0.51, 0.70]).allSatisfy { near($0, Flow.release + Flow.flight * $1) })
        // the trains: charge taps until just before COMPRESS, throbs until the 130 ms breathless hold
        let train = CoinCues.charging.filter(\.train)
        #expect(train.allSatisfy { ($0.t > Flow.charge && $0.t < Flow.compress - 0.055) || ($0.t > Flow.compress + 0.15 && $0.t < Flow.release - 0.13) })
    }

    @Test func coinHapticsSitOnTheirBeats() {
        let hits = CoinCues.track.filter { !$0.train }
        #expect(hits.first.map { near($0.t, CMTime.impact) && $0.feel == .heavy } == true)
        #expect(hits.contains { near($0.t, CMTime.drainEnd) && $0.feel == .click })
        #expect(hits.contains { near($0.t, CMTime.coinLand) && $0.feel == .heavy })
        #expect(hits.contains { near($0.t, CMTime.coinLand + 0.21) && $0.feel == .tick })
        // nothing as the pour stops: the rumble stopping dead is the signal
        #expect(!CoinCues.track.contains { near($0.t, CMTime.pourEnd) })
        #expect(CoinCues.rumble(out: nil, t: CMTime.pourEnd) == nil)
        #expect(CoinCues.rumble(out: nil, t: CMTime.pourEnd - 0.01) != nil)
        // and quiet through the breathless hold before the release
        #expect(CoinCues.rumble(out: Flow.release - 0.05, t: nil) == nil)
    }

    @Test func theWholeFlowFiresEachCoinCueOnce() {
        let rec = Recorder()
        let flow = TickFlowModel(output: rec)
        let dt = 1.0 / 120
        while flow.since < Flow.button + 0.1 { flow.tick(dt) }
        rec.sounds.removeAll()
        rec.haptics.removeAll()
        flow.continueToCoin()
        while flow.coinT < CMTime.total {
            rec.now = flow.coinT
            flow.tick(dt)
            rec.now = flow.coinT
        }
        let names = rec.sounds.map(\.name)
        #expect(names.filter { $0 == "sfx_launch" }.count == 1)
        #expect(names.filter { $0 == "sfx_plaza_impact" }.count == 1)
        #expect(!names.contains("sfx_tumble"))
        #expect(!names.contains("sfx_clink"))
        #expect(names.filter { $0 == "sfx_sparkle" }.count == 1)
        // the space pour rings on in its reverb as it hits
        #expect(names.filter { $0 == "sfx_pour_space_tail" }.count == 1)
        #expect(!names.contains { $0.hasPrefix("sfx_seal_") })
        #expect(flow.canTalkAgain)
    }

    @Test func scrubbingTheCoinLabFiresNothing() {
        let rec = Recorder()
        let lab = CoinMomentModel(output: rec)
        for to in stride(from: lab.start, through: CMTime.total, by: 0.02) { lab.scrub(to: to) }
        #expect(rec.sounds.isEmpty && rec.haptics.isEmpty)
    }
}
