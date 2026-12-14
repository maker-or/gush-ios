import SwiftUI

/// The daily commitment shown at the top of Home. It takes the knock when a new gem lands on it.
struct HomeDailyTicket: View {
    let date: Date
    let isVisible: Bool
    var showsSummary = false
    var pendingGem: GemReward?
    var previewGems: PreviewGems?
    var impact: GemImpact?

    @Environment(GushStore.self) private var store
    @Environment(\.calendar) private var calendar
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(GushStore.dailyTalkGoalKey) private var savedGoal = 0
    @AppStorage(GushStore.reminderCountKey) private var legacyReminders = 0
    /** the last knock that has finished playing */
    @State private var settledImpact: GemImpact?

    private static let rippleMargin: CGFloat = 24

    /** worked out rather than stored, so the reaction starts on the very frame the gem lands */
    private var playing: GemImpact? {
        guard let impact, !reduceMotion, impact != settledImpact,
              // a gem that landed on yesterday's ticket doesn't knock today's
              calendar.isDate(impact.day, inSameDayAs: date) else { return nil }
        return impact
    }

    var body: some View {
        let gems = gems
        TimelineView(.animation(paused: playing == nil)) { timeline in
            let recoil = GemRecoil(time: playing.map { max(0, timeline.date.timeIntervalSince($0.date)) },
                                    completesGoal: playing?.completesGoal ?? false, force: playing?.force ?? 1)
            ticket(gems, recoil: recoil)
        }
        .aspectRatio(TicketTokens.width / TicketTokens.height, contentMode: .fit)
        .frame(maxWidth: 324)
        .environment(\.ticketIsVisible, isVisible && playing == nil)
        .task {
            // compiled ahead, so the first landing doesn't wait for it
            try? await ShaderLibrary.ticketRipple(.float2(0, 0), .float(0), .float(0)).compile(as: .distortionEffect)
        }
        .task(id: impact) {
            guard let impact else { return }
            let length = impact.completesGoal ? GemRecoil.goalLength : GemRecoil.length
            do { try await Task.sleep(for: .seconds(max(0, length - Date.now.timeIntervalSince(impact.date)))) } catch { return }
            settledImpact = impact
        }
    }

    private func ticket(_ gems: TicketGems, recoil: GemRecoil) -> some View {
        GeometryReader { geometry in
            let scale = geometry.size.width / TicketTokens.width
            let hit = CGPoint(x: geometry.size.width / 2 + gems.layout.offset(for: gems.landed) * scale,
                              y: gems.layout.centerY(for: gems.landed) * scale)
            let lean = (hit.x / max(1, geometry.size.width) - 0.5) * recoil.dip
            ZStack(alignment: .topLeading) {
                let face = paper(gems, recoil: recoil, hit: hit, scale: scale)
                if let ripple = recoil.ripple {
                    face
                        .padding(Self.rippleMargin)
                        .distortionEffect(
                            ShaderLibrary.ticketRipple(
                                .float2(Float(hit.x + Self.rippleMargin), Float(hit.y + Self.rippleMargin)),
                                .float(Float(ripple)), .float(recoil.completesGoal ? 9 : 6)),
                            maxSampleOffset: CGSize(width: 10, height: 10))
                        .padding(-Self.rippleMargin)
                } else {
                    face
                }
                gemRow(gems, recoil: recoil, size: geometry.size, scale: scale)
                if showsSummary {
                    ticketSummary(gems, scale: scale)
                        .position(x: geometry.size.width / 2, y: 316 * scale)
                }
            }
            .scaleEffect(recoil.swell)
            .rotationEffect(.degrees(lean * 0.45))
            .rotation3DEffect(.degrees(recoil.dip * 0.5), axis: (x: -1, y: 0, z: 0), perspective: 0.5)
            .offset(y: recoil.dip)
        }
    }

    /// The exposed stub gives the goal a readable count, including when it takes two rows.
    private func ticketSummary(_ gems: TicketGems, scale: CGFloat) -> some View {
        let earned = gems.completed == gems.goal
        return VStack(spacing: 8 * scale) {
            Text(earned ? "TICKET EARNED" : "DAILY GOAL")
                .font(TicketFont.finePrint(size: max(11, 12 * scale)))
                .tracking(2 * scale)
            Group {
                if gems.extra > 0 {
                    Text("\(gems.total) Gems today")
                } else {
                    Text("\(gems.total) of \(gems.goal) Gems")
                }
            }
            .font(TicketFont.hero(size: max(16, 20 * scale)))
            .monospacedDigit()
        }
        .foregroundStyle(earned ? TicketTokens.goldInk : TicketTokens.paperInk)
        .blendMode(.multiply)
        .accessibilityHidden(true)
    }

    /** The ticket itself. A day that's just been finished is still paper, with the foil spreading over it. */
    private func paper(_ gems: TicketGems, recoil: GemRecoil, hit: CGPoint, scale: CGFloat) -> some View {
        // while the day's last gem is still on its way the foil waits under the socket, a speck:
        // building it at the moment of impact would drop frames
        let waiting = gems.expectsGem && gems.landingCompletesGoal && !reduceMotion
        let spreading = recoil.foil < 1 || waiting
        let spot = waiting ? CGPoint(x: targetX(gems, scale: scale), y: gems.layout.centerY(for: gems.target) * scale) : hit
        let radius = waiting ? 1 : max(1, recoil.foil * 520 * scale)
        return face(gems, foiled: !spreading)
            .overlay {
                if spreading {
                    // while it waits it's drawn as finished, so the gold is ready the moment the gem lands
                    face(gems, foiled: true, finished: waiting)
                        .mask { Circle().frame(width: radius * 2, height: radius * 2).position(spot) }
                        .accessibilityHidden(true)
                    // the bright lip of the foil as it runs out to the edges
                    Circle()
                        .stroke(.white.opacity(waiting ? 0.01 : 0.9 * (1 - recoil.foil)), lineWidth: 16 * scale)
                        .blur(radius: 5 * scale)
                        .frame(width: radius * 2, height: radius * 2)
                        .position(spot)
                        .mask { TicketShape() }
                        .allowsHitTesting(false)
                }
            }
    }

    private func targetX(_ gems: TicketGems, scale: CGFloat) -> CGFloat {
        (TicketTokens.width / 2 + gems.layout.offset(for: gems.target)) * scale
    }

    private func face(_ gems: TicketGems, foiled: Bool, finished: Bool = false) -> some View {
        GoldenTicketView(date: date, goal: gems.goal, completed: finished ? gems.goal : gems.total,
                         claimedAt: gems.claimedAt, castsShadow: false,
                         sockets: TicketSockets(layout: gems.layout, empty: gems.empty, foiled: foiled))
    }

    private func gemRow(_ gems: TicketGems, recoil: GemRecoil, size: CGSize, scale: CGFloat) -> some View {
        let diameter = gems.layout.width * scale
        return ForEach(0..<max(gems.layout.count, gems.target + 1), id: \.self) { index in
            let cut = GemCut.socket(at: index)
            // the gems turn with the ticket: they go lavender as the foil spreads over a finished day
            let color = TicketTokens.gem(at: index, golden: gems.completed >= gems.goal ? Double(recoil.foil) : 0)
            let isExtra = index == gems.goal
            let filled = isExtra ? gems.extra > 0 : index < gems.completed
            let pose = recoil.gem(at: index, landed: gems.landed)
            Group {
                if filled { RewardGem(cut: cut, color: color) } else { Color.clear }
            }
            .frame(width: diameter, height: diameter)
            .scaleEffect(x: 1 / pose.stretch, y: pose.stretch, anchor: .bottom)
            .offset(y: -pose.lift * scale)
            .overlay(alignment: .bottom) {
                if isExtra, gems.extra > 1 {
                    Text("×\(gems.extra)")
                        .font(.system(size: 11 * scale, weight: .semibold, design: .rounded))
                        .fixedSize()
                        .foregroundStyle(TicketTokens.goldInk)
                        .offset(y: 13 * scale)
                }
            }
            .anchorPreference(key: GemLandingAnchor.self, value: .bounds) {
                gems.target == index
                    // it lands on the ticket as it is now: paper, or foil for a bonus gem after the goal
                    ? GemLandingAnchor.Location(bounds: $0, cut: cut,
                                                 color: TicketTokens.gem(at: index, golden: gems.completed >= gems.goal ? 1 : 0),
                                                 completesGoal: gems.landingCompletesGoal,
                                                 day: date, receives: gems.expectsGem) : nil
            }
            .position(x: size.width / 2 + gems.layout.offset(for: index) * scale,
                      y: gems.layout.centerY(for: index) * scale)
        }
        .accessibilityHidden(true)
    }

    private var gems: TicketGems {
        let configured = GushStore.dailyTalkGoal(saved: savedGoal, legacyReminders: legacyReminders)
        let recordings = store.ticketGems(on: date, calendar: calendar)
        let goal = recordings.first?.commitment ?? configured
        // a saved recording isn't shown until its gem lands
        let isHeldBack = pendingGem?.slotID.map { id in recordings.contains { $0.id == id } } ?? false
        // a saved recording only lands on the day it was kept: past midnight it isn't this ticket's
        let expectsGem = pendingGem.map { $0.slotID == nil || isHeldBack } ?? false
        // practice gems from the states gallery only count on the day they landed
        let practice = previewGems.map { calendar.isDate($0.day, inSameDayAs: date) ? $0.count : 0 } ?? 0
        let shown = isHeldBack ? recordings.filter { $0.id != pendingGem?.slotID } : recordings
        let total = shown.count + practice
        let claimedAt = goal > 0 && shown.count >= goal ? shown[goal - 1].keptAt ?? shown[goal - 1].date : nil
        return TicketGems(goal: goal, total: total, expectsGem: expectsGem, claimedAt: claimedAt)
    }
}

/// Which gems the ticket shows, and where the next one goes.
private struct TicketGems {
    let goal: Int
    let total: Int
    /** a gem is on its way to this ticket */
    let expectsGem: Bool
    /** when the day's last needed Gem was kept */
    let claimedAt: Date?

    var completed: Int { min(total, goal) }
    /** past the goal they share one bonus gem */
    var extra: Int { max(0, total - goal) }
    /** the next gem's place */
    var target: Int { completed }
    /** the newest gem's place */
    var landed: Int { max(0, min(total - 1, goal)) }
    var landingCompletesGoal: Bool { total == goal - 1 }
    private var showsBonus: Bool { extra > 0 || (expectsGem && target == goal) }
    var layout: TicketGemLayout { TicketGemLayout(goal: goal, count: goal + (showsBonus ? 1 : 0)) }
    var empty: Range<Int> { completed..<max(completed, extra > 0 ? goal : layout.count) }
}

/// Rows of gems under the date. The bonus gem counts, so a row with it is still centred.
struct TicketGemLayout {
    let goal: Int
    let count: Int

    init(goal: Int, count: Int? = nil) {
        self.goal = goal
        self.count = max(1, count ?? goal)
    }

    private static let columns = 4
    var width: CGFloat { goal <= 2 ? (count <= 2 ? 56 : 48) : 40 }
    private var pitch: CGFloat { width + 7 }
    /** room for the bonus gem is always kept, so earning it doesn't move the sheet */
    var bottom: CGFloat { centerY(for: goal) + width / 2 + 12 }

    func offset(for index: Int) -> CGFloat {
        let row = index / Self.columns
        let inRow = min(Self.columns, max(1, count - row * Self.columns))
        return (CGFloat(index % Self.columns) - CGFloat(inRow - 1) / 2) * pitch
    }

    func centerY(for index: Int) -> CGFloat {
        180 + CGFloat(index / Self.columns) * (pitch + 2)
    }
}

struct GemLanding: Equatable {
    let rect: CGRect
    let cut: GemCut
    /** the ticket's shade where it lands */
    let color: Color
    /** it's the last gem the day needs */
    let completesGoal: Bool
    /** the ticket's day */
    let day: Date
    /** false when the gem on its way belongs to another day's ticket */
    var receives = true
}

/// Gems landed by the states gallery's practice runs: shown on that day's ticket, never saved.
struct PreviewGems: Equatable {
    let day: Date
    var count: Int
}

struct GemLandingAnchor: PreferenceKey {
    struct Location {
        let bounds: Anchor<CGRect>
        let cut: GemCut
        let color: Color
        let completesGoal: Bool
        let day: Date
        let receives: Bool
    }

    static let defaultValue: Location? = nil

    static func reduce(value: inout Location?, nextValue: () -> Location?) {
        value = nextValue() ?? value
    }
}
