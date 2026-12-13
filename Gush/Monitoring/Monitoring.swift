import SwiftUI
import UIKit

/// The only high-frequency measurements are local counters, active during motion.
private final class AnimationProbe {
    private let kind: PerformanceReport.Animation
    private let activity: NSObjectProtocol?
    private var intervals = PerformanceReport.Intervals()
    private var link: CADisplayLink?
    private let started = ContinuousClock.now
    private var previous: ContinuousClock.Instant?

    init(_ kind: PerformanceReport.Animation) {
        self.kind = kind
        // Scroll views already participate in Apple's hitch metrics. Also mark
        // the custom animations so iOS can measure the frames it presents.
        activity = switch kind {
        case .rearrange, .peelAndPlace, .gem:
            ProcessInfo.processInfo.beginActivity(options: .animationTrackingEnabled, reason: "Gush.\(kind.rawValue)")
        case .homeScroll, .homeScrollWith12OrMore, .archiveScroll:
            nil
        }
        let link = CADisplayLink(target: self, selector: #selector(tick))
        self.link = link
        link.add(to: .main, forMode: .common)
    }

    @objc private func tick() {
        let now = ContinuousClock.now
        if let previous {
            intervals.sample(milliseconds: previous.duration(to: now).elapsedSeconds * 1000)
        }
        previous = now
        // A finger held down indefinitely must never leave a display link running.
        if started.duration(to: now) >= .seconds(10) { stop() }
    }

    func stop() {
        guard let link else { return }
        link.invalidate()
        self.link = nil
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        if intervals.count > 0 { Performance.record(.animation(kind, intervals)) }
    }
}

private struct MeasuredAnimation: ViewModifier {
    let kind: PerformanceReport.Animation?
    @Environment(\.scenePhase) private var phase
    @State private var probe: AnimationProbe?

    func body(content: Content) -> some View {
        content
            .onChange(of: phase == .active ? kind : nil, initial: true) { _, active in
                probe?.stop()
                probe = active.map(AnimationProbe.init)
            }
            .onDisappear {
                probe?.stop()
                probe = nil
            }
    }
}

private struct MeasuredScroll: ViewModifier {
    let kind: PerformanceReport.Animation
    @State private var scrolling = false

    func body(content: Content) -> some View {
        content
            .onScrollPhaseChange { _, phase in scrolling = phase.isScrolling }
            .measureAnimation(scrolling ? kind : nil)
    }
}

extension View {
    func measureAnimation(_ kind: PerformanceReport.Animation?) -> some View {
        modifier(MeasuredAnimation(kind: kind))
    }

    func measureScroll(_ kind: PerformanceReport.Animation) -> some View {
        modifier(MeasuredScroll(kind: kind))
    }
}
