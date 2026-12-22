import Testing
@testable import Gush

struct ChestMotionTests {
    private func advance(_ motion: inout ChestMotion, _ ms: Int) -> [ChestMotion.Cue] {
        (0..<(ms / 5)).compactMap { _ in motion.advance(seconds: 0.005) }
    }

    @Test func sealedUntilUnlock() {
        var scene = ChestMotion(reduced: false)
        #expect(scene.tap() == nil)
        #expect(advance(&scene, 500) == [.land])
        #expect(scene.phase == .idle)
        #expect(advance(&scene, 820) == [.hop(0)])
        #expect(scene.pose.jump == 1)
        #expect(advance(&scene, 500) == [.reply(0)])
        #expect(advance(&scene, 3200) == [.hop(1), .reply(1)])
        #expect(scene.pose.yaw < 0)
        #expect(scene.pose.jump == 0)
        #expect(scene.pose.lid == 0 && scene.pose.glow == 0)
        #expect(scene.tap() == .unlock)
        #expect(advance(&scene, 145).isEmpty)
        #expect(scene.pose.lid == 0)
        #expect(advance(&scene, 145).isEmpty)
        #expect(scene.pose.glow > 0 && scene.pose.lid > 0)
        #expect(advance(&scene, 10) == [.reveal])
        #expect(advance(&scene, 150).isEmpty)
        #expect(scene.pose.rise > 0 && scene.pose.exit < 1)
    }

    @Test func extraTapsCannotSkipThePeel() {
        var scene = ChestMotion(reduced: false)
        _ = advance(&scene, 500)
        #expect(scene.tap() == .unlock)
        for _ in 0..<3 { #expect(scene.tap() == nil) }
        #expect(advance(&scene, 915) == [.reveal])
        #expect(scene.phase == .opening)
        #expect(advance(&scene, 5).isEmpty)
        #expect(scene.phase == .ready)
        #expect(scene.pose.rise == 1 && scene.pose.exit == 1)
        #expect(scene.tap() == nil)
        #expect(advance(&scene, 1500).isEmpty)
        #expect(scene.phase == .ready)
    }

    @Test func reducedMotionUsesStaticPoses() {
        var scene = ChestMotion(reduced: true)
        #expect(advance(&scene, 5000) == [.land])
        #expect(scene.pose.jump == 0 && scene.ambient == 0)
        #expect(scene.tap() == .unlock)
        #expect(advance(&scene, 300) == [.reveal])
        #expect(scene.pose.exit == 1 && scene.pose.rise == 1)
        #expect(scene.tap() == nil)
        #expect(scene.phase == .ready)
    }
}
