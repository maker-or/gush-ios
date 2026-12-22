import SwiftUI

/**
 * "your life": Home zoomed out. One month at a time, newest first, each day showing its latest
 * sticker; a dropdown picks another month. Keeping to one month and one sticker a day keeps the
 * Metal stickers on screen few, so it scrolls smoothly. Pinch Home together to get here; tap a day
 * to spread it out; pinch the day together to put it back. Today is Home, so tapping it goes back.
 * In an opened day, tap a sticker to hear that moment again: it lifts onto a sheet with what was said.
 *
 * Past days use the saved journal. Sample history is visible only in test-data and preview modes.
 */
struct LifeScreen: View {
    @Environment(GushStore.self) private var store
    var onToday: () -> Void = {}
    /** open straight onto a past day with its first sticker lifted (`-screen life-moment`) */
    var showMoment = false

    @State private var open: LifeDay?
    /** the month on show: nil is the newest */
    @State private var monthStart: Date?
    @State private var pinchFired = false

    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var lift
    @State private var picked: Int?

    var body: some View {
        GeometryReader { geometry in
            let panes = geometry.journalPanes(widthClass)
            let bounds = CGRect(origin: .zero, size: geometry.size)
            let calendar = panes?.first ?? bounds
            let months = months
            let month = months.first { $0.start == monthStart } ?? months.first
            let displayed = open ?? (panes == nil ? nil : month.flatMap { latestDay(in: [$0]) })
            let browsing = panes != nil || open == nil

            ZStack {
                calendarView(months, showing: month, width: calendar.width, paired: panes != nil,
                             selected: displayed?.id, suggested: open == nil)
                    .clipped()
                    .journalFrame(calendar)
                    .scaleEffect(browsing || reduceMotion ? 1 : 1.5)
                    .opacity(browsing ? 1 : 0)
                    .allowsHitTesting(browsing && picked == nil)
                    .accessibilityHidden(!browsing || picked != nil)

                if let day = displayed {
                    DayCanvas(day: day, paired: panes != nil, lift: lift, picked: picked,
                              onClose: closeDay) { index in
                        withAnimation(zoom) {
                            open = day
                            picked = index
                        }
                    }
                    .id(day.id)
                    .journalFrame(panes?.second ?? bounds)
                    .transition(reduceMotion || panes != nil ? .opacity : .scale(scale: 0.35).combined(with: .opacity))
                    .accessibilityHidden(picked != nil)
                } else if let panes {
                    ContentUnavailableView("your days", systemImage: "calendar",
                                           description: Text("Your recorded moments will appear here."))
                        .journalFrame(panes.second)
                }

                if let picked, let open, open.moments.indices.contains(picked) {
                    MomentPresentation(moment: open.moments[picked], id: picked, lift: lift) {
                        withAnimation(zoom) { self.picked = nil }
                    }
                }
            }
        }
        .background { Color.white.ignoresSafeArea() }
        .sensoryFeedback(.impact(weight: .light), trigger: open?.id)
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
        .onAppear {
            guard showMoment, let month = months.last,
                  let day = month.days.first(where: { $0.moments.count >= 3 }) else { return }
            // show the day's month too, so a book's calendar page can mark it
            monthStart = month.start
            open = day
            picked = 0
        }
    }

    private var zoom: Animation { reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.45, bounce: 0.15) }

    /// A suggestion fills the detail page without navigating on the user's behalf.
    private func latestDay(in months: [Month]) -> LifeDay? {
        for month in months {
            if let day = month.days.last(where: { !$0.isToday && !$0.moments.isEmpty }) { return day }
        }
        return months.first?.days.last { !$0.moments.isEmpty }
    }

    private func closeDay() {
        withAnimation(zoom) { open = nil }
    }

    /// `suggested`: the detail shows the latest day rather than one the user picked.
    private func calendarView(_ months: [Month], showing month: Month?, width: CGFloat, paired: Bool,
                              selected: Date?, suggested: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                BackButton(label: "Back to today", action: onToday)
                if paired { calendarTitle }
                Spacer(minLength: 0)
                if let month { monthPicker(months, showing: month) }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)

            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if !paired { calendarTitle.padding(.top, 12).padding(.bottom, 18) }
                        if let month {
                            monthGrid(month, width: width, selected: selected)
                                .id(month.start)
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, paired ? 18 : 0)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
                .accessibilityIdentifier("archiveCalendar")
                .measureScroll(.archiveScroll)
                .onChange(of: width, initial: true) { _, _ in
                    // Keep the current day beside its detail when the calendar changes columns.
                    if paired, let selected { reader.scrollTo(selected, anchor: .bottom) }
                }
                .onChange(of: suggested ? selected : nil) { _, latest in
                    // Closing a day brings back the suggestion. A tapped day is already in view.
                    if paired, let latest { reader.scrollTo(latest, anchor: .bottom) }
                }
            }
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        guard !pinchFired, value.magnification > 1.3 else { return }
                        pinchFired = true
                        onToday()
                    }
                    .onEnded { _ in pinchFired = false }
            )
            .accessibilityAction(.escape, onToday)
        }
    }

    /** "dec ’26 ⌄": a glass dropdown of every month that has days in it */
    private func monthPicker(_ months: [Month], showing month: Month) -> some View {
        Menu {
            Picker("Month", selection: Binding(
                get: { month.start },
                set: { start in
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                        monthStart = start
                        open = nil
                    }
                })) {
                ForEach(months, id: \.start) { month in
                    Text(Self.monthTitle(month.start)).tag(month.start)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text(Self.monthTitle(month.start))
                    .font(.system(size: 17, weight: .semibold))
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundStyle(Gush.ink)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .glassEffect(.regular.interactive(), in: .capsule)
        }
        .accessibilityLabel("Month")
        .accessibilityValue(month.start.formatted(.dateTime.month(.wide).year()))
        .accessibilityIdentifier("archiveMonth")
    }

    private var calendarTitle: some View {
        Text("your life")
            .font(.system(size: 44, weight: .bold))
            .tracking(-1.6)
            .foregroundStyle(Gush.ink)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: - months

    private struct Month {
        let start: Date
        let days: [LifeDay]
    }

    private var months: [Month] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        guard let thisMonth = cal.dateInterval(of: .month, for: today)?.start,
              let lastMonth = cal.date(byAdding: .month, value: -1, to: thisMonth) else { return [] }
        let archive = store.archive(calendar: cal, today: today)
        var starts = Set(archive.keys.compactMap { cal.dateInterval(of: .month, for: $0)?.start })
        starts.insert(thisMonth)
        if store.showsSampleHistory { starts.insert(lastMonth) }

        func days(from start: Date, through end: Date) -> [LifeDay] {
            var out: [LifeDay] = []
            var date = start
            while date <= end {
                let isToday = cal.isDate(date, inSameDayAs: today)
                let real = archive[date] ?? []
                let samples = !isToday && store.showsSampleHistory && start >= lastMonth
                    ? LifeSample.moments(for: date) : []
                out.append(LifeDay(date: date, moments: real + samples, isToday: isToday))
                guard let next = cal.date(byAdding: .day, value: 1, to: date) else { break }
                date = next
            }
            return out
        }

        return starts.sorted(by: >).compactMap { start in
            guard let interval = cal.dateInterval(of: .month, for: start),
                  let lastDay = cal.date(byAdding: .day, value: -1, to: interval.end) else { return nil }
            return Month(start: start, days: days(from: start, through: min(today, lastDay)))
        }
    }

    private func monthGrid(_ month: Month, width: CGFloat, selected: Date?) -> some View {
        let count = width >= 580 ? 6 : width >= 420 ? 4 : width >= 316 ? 3 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: count)
        return LazyVGrid(columns: columns, spacing: 18) {
            ForEach(month.days) { day in
                DayCell(day: day, selected: day.id == selected) {
                    if day.isToday {
                        onToday()
                    } else if !day.moments.isEmpty {
                        withAnimation(zoom) { open = day }
                    }
                }
                .id(day.id)
            }
        }
    }

    /** "dec '26" */
    static func monthTitle(_ date: Date) -> String {
        let month = date.formatted(.dateTime.month(.abbreviated)).lowercased()
        let year = Calendar.current.component(.year, from: date) % 100
        return "\(month) \u{2019}\(String(format: "%02d", year))"
    }
}

/**
 * The way back from every zoomed-in view: a chevron in a glass circle, top left, where people
 * look for back. Pinching does the same, but a button is always there for anyone who can't pinch.
 */
struct BackButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.backward")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Gush.ink)
                .frame(width: 44, height: 44)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/** One day in your life. */
struct LifeDay: Identifiable, Equatable {
    var id: Date { date }
    let date: Date
    let moments: [LifeMoment]
    var isToday = false
}

/** One moment kept that day: its sticker, when, and what was said. */
struct LifeMoment: Equatable {
    let kind: StickerKind
    let time: String
    let said: String
    var recording: VoiceRecording? = nil

    /** The original recording's length, or an estimate for sample moments. */
    var duration: TimeInterval { recording?.duration ?? max(4, Double(said.split(separator: " ").count) * 0.42 + 2) }
}

// MARK: - a day, small

/** Where each sticker sits when a day is spread out: its turn and size. */
private let pileSpots: [(rotation: Double, scale: CGFloat)] = [
    (-10, 1.0), (12, 0.92), (3, 1.04), (-7, 0.94), (9, 0.9), (-3, 0.88), (6, 0.9),
]

/**
 * A day in the month: its stickers stacked one on another, the latest on top and straight, the
 * earlier ones peeking out at an angle underneath. A day keeps five at most, so that's the stack.
 */
private struct DayCell: View {
    let day: LifeDay
    let selected: Bool
    let onOpen: () -> Void

    /** a day's most stickers */
    private static let stackDepth = 5
    /** how far each sticker under the top one is turned: the top one sits straight */
    private static let turns: [Double] = [0, -9, 8, -5, 11]

    /** held: the stack fans out like a hand of cards, until it's let go */
    @State private var fanned = false
    /** that touch was a peek, so letting go doesn't open the day too */
    @State private var peeked = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let side = geo.size.width
                let stack = Array(day.moments.suffix(Self.stackDepth).enumerated())
                // in an outer column the fan moves inward, so none of it leaves the page
                let reach = side * (0.12 * Double(stack.count - 1) + 0.45) * 1.12
                let page = geo.bounds(of: .scrollView) ?? CGRect(x: 0, y: 0, width: side, height: side)
                let inward = max(0, reach - (side / 2 - page.minX)) - max(0, reach - (page.maxX - side / 2))
                ZStack {
                    ForEach(stack, id: \.offset) { depth, moment in
                        // counted from the top: 0 is the latest
                        let under = stack.count - 1 - depth
                        let turn = Self.turns[under % Self.turns.count]
                        // its place in the hand, left to right, -2 … 2
                        let card = Double(depth) - Double(stack.count - 1) / 2
                        StickerThumbnail(kind: moment.kind, width: side * 0.74, fitSquare: true)
                            .rotationEffect(.degrees(fanned ? card * 13 : turn))
                            .offset(x: fanned ? card * side * 0.24 : turn * side * 0.006,
                                    y: fanned ? card * card * side * 0.035 - side * 0.1 : -CGFloat(under) * side * 0.035)
                            // dealt one after another
                            .animation(.spring(duration: 0.38, bounce: 0.35).delay(fanned ? Double(under) * 0.03 : 0), value: fanned)
                    }
                }
                .scaleEffect(fanned ? 1.12 : 1)
                .offset(x: fanned ? inward : 0)
                .animation(.spring(duration: 0.38, bounce: 0.35), value: fanned)
                .frame(width: side, height: side)
            }
            .aspectRatio(1, contentMode: .fit)

            dateLabel
                .padding(.vertical, 3)
                .frame(maxWidth: .infinity)
                .background(selected ? DayBar.fill.opacity(0.18) : Color.clear, in: Capsule())
        }
        .opacity(day.moments.isEmpty ? 0.55 : 1)
        .contentShape(.rect)
        .onTapGesture { if peeked { peeked = false } else { onOpen() } }
        .onLongPressGesture(minimumDuration: 0.28, maximumDistance: 24) {
            guard !reduceMotion, !day.moments.isEmpty else { return }
            fanned = true
            peeked = true
        } onPressingChanged: { pressing in
            if pressing { peeked = false } else { fanned = false }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: fanned) { _, now in now }
        // over its neighbours
        .zIndex(fanned ? 1 : 0)
        .task {
            guard Egg.demo("day"), Calendar.current.component(.day, from: day.date) == 4 else { return }
            try? await Task.sleep(for: .seconds(4))
            fanned = true
            try? await Task.sleep(for: .seconds(2))
            fanned = false
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(day.isToday || !day.moments.isEmpty ? .isButton : [])
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityHint(day.isToday ? "Goes back to today" : "")
    }

    private var dateLabel: some View {
        let cal = Calendar.current
        return HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(cal.component(.day, from: day.date), format: .number)
                .font(.system(size: 22, weight: .regular))
                .monospacedDigit()
            Text(day.isToday ? "today" : day.date.formatted(.dateTime.weekday(.abbreviated)).lowercased())
                .font(.system(size: 13, weight: .medium))
        }
        .foregroundStyle(day.isToday ? Gush.ink : Gush.ink.opacity(0.45))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private var accessibilityText: String {
        let date = day.date.formatted(date: .long, time: .omitted)
        switch day.moments.count {
        case 0: return date
        case 1: return "\(date), 1 moment"
        default: return "\(date), \(day.moments.count) moments"
        }
    }
}

// MARK: - a day, spread out

/// Show a scrollable spread on a phone. Alongside the calendar there's room for
/// a time and a few words to help find a recording before opening the player.
private struct DayCanvas: View {
    let day: LifeDay
    let paired: Bool
    let lift: Namespace.ID
    let picked: Int?
    let onClose: () -> Void
    let onPick: (Int) -> Void

    @State private var spread = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let side = min(210, max(1, (geometry.size.width - 32 - 8) / 2))
            ScrollView {
                VStack(spacing: 18) {
                    heading
                    if paired {
                        LazyVStack(spacing: 16) {
                            ForEach(day.moments.indices, id: \.self) { index in
                                sticker(index, side: min(132, max(80, geometry.size.width * 0.32)))
                            }
                        }
                        .frame(maxWidth: 520)
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 10) {
                            ForEach(day.moments.indices, id: \.self) { index in
                                sticker(index, side: side)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 24)
            }
            .scrollIndicators(.hidden)
            .accessibilityIdentifier("archiveMoments")
            .scrollBounceBehavior(.basedOnSize)
        }
        // Keep scrolling rows inside the page, including at the system's bottom inset.
        .background(paired ? Color(white: 0.96) : Color.clear)
        .clipShape(.rect(cornerRadius: paired ? 34 : 0, style: .continuous))
        .contentShape(.rect)
        .simultaneousGesture(
            MagnifyGesture()
                .onChanged { value in
                    guard picked == nil, value.magnification < 0.8 else { return }
                    onClose()
                }
        )
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, onClose)
        .overlay(alignment: .topLeading) {
            if !paired {
                BackButton(label: "Back to your life", action: onClose)
                    .padding(.leading, 16)
                    .padding(.top, 4)
            }
        }
        .onAppear { spread = true }
    }

    @ViewBuilder private var heading: some View {
        Group {
            if paired {
                VStack(spacing: 4) {
                    Text(day.date.formatted(.dateTime.day().month(.wide)).lowercased())
                        .font(.system(size: 34, weight: .semibold)).tracking(-1.2)
                    Text(day.moments.count == 1 ? "1 moment" : "\(day.moments.count) moments")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            } else {
                VStack(spacing: -16) {
                    Text(Calendar.current.component(.day, from: day.date), format: .number)
                        .font(.system(size: 96, weight: .regular))
                        .monospacedDigit()
                        .tracking(-4)
                    Text(day.date.formatted(.dateTime.month(.abbreviated)).lowercased())
                        .font(.system(size: 56, weight: .medium))
                        .tracking(-2.5)
                }
                .foregroundStyle(Gush.ink.opacity(0.35))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.date.formatted(date: .complete, time: .omitted))
        .accessibilityIdentifier("archiveDay")
        .accessibilityAddTraits(.isHeader)
    }

    private func sticker(_ index: Int, side: CGFloat) -> some View {
        let moment = day.moments[index]
        let spot = pileSpots[index % pileSpots.count]
        let preview = moment.said.isEmpty ? StickerName.words(moment.kind) : moment.said
        return Button { onPick(index) } label: {
            HStack(spacing: 12) {
                ZStack {
                    if picked != index {
                        StickerThumbnail(kind: moment.kind, width: side * 0.84 * spot.scale, fitSquare: true)
                            .matchedGeometryEffect(id: index, in: lift)
                            .rotationEffect(.degrees(spot.rotation * 0.7))
                    }
                }
                .frame(width: side, height: side)
                if paired {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(moment.time)
                            .font(.subheadline.weight(.medium))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                        Text(preview)
                            .font(.body.weight(.medium))
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.trailing, 8)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .scaleEffect(spread || reduceMotion ? 1 : 0.65)
        .animation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.25).delay(Double(min(index, 5)) * 0.04), value: spread)
        .accessibilityLabel(moment.time.isEmpty ? moment.kind.key : "\(moment.time), \(moment.kind.key)")
        .accessibilityValue(paired ? preview : "")
        .accessibilityIdentifier("archiveMoment-\(index)")
    }
}

// MARK: - sample past days

enum LifeSample {
    static let pool: [(StickerKind, String)] = [
        (.crayon("late pasta"), "pasta at ten at night because why not. no regrets, a little garlic."),
        (.knit("flat|day 16"), "sixteen days in the new flat. it finally smells like us."),
        (.pastel("I ♥ NO"), "said no to the extra project. felt scary for a minute, then honestly great."),
        (.knit("cafe|with dad"), "dad tried oat milk. he will not be trying it again. we laughed so hard."),
        (.pastel("best day|ever"), "got the call. i got it. best day ever, no notes."),
        (.pastel("I ♥ GUSH"), "told everyone about it at dinner. couldn't stop talking."),
        (.crayon("waitlist"), "joined the pottery waitlist. future me is going to thank me."),
        (.crayon("brb!"), "stepped out of the meeting to breathe for five minutes. needed that."),
        (.pastel("so good"), "the dumplings from the place near the station. so good i went back for more."),
        (.crayon("car cry"), "cried in the car before work. the good kind. that song came on and it just happened."),
        (.pastel("window|seat"), "got the window seat on the train and watched the fields go gold."),
        (.crayon("forever|young"), "found old photos of us at nineteen. we looked so young and so sure."),
        (.pastel("weird huh?"), "ran into my old teacher at the supermarket. she remembered my name. weird, huh?"),
        (.pastel("omw|k"), "sam texted omw and then was forty minutes late. classic sam."),
        (.crayon("high|score"), "beat my own record on the morning run. legs are jelly but i'm proud."),
        (.crayon("golden hour"), "walked home at golden hour and everything looked like a film."),
        (.knit("rain|again"), "rain again. stayed in, made soup, called mum. not a bad day."),
        (.pastel("so much|sun"), "walked the long way. it was so sunny i forgot my headphones were off."),
        (.crayon("yay!"), "the plant i thought was dead has a new leaf. yay!"),
        (.pastel("I ♥ SUN"), "first warm morning in weeks. coffee on the step, eyes closed."),
    ]

    static let times = ["7:40 am", "9:15 am", "12:30 pm", "3:05 pm", "6:20 pm", "9:45 pm"]

    /** how many moments each day of the month kept (0 to 5), so some days are full and some empty */
    static let counts = [2, 0, 3, 5, 1, 0, 4, 2, 3, 1, 5, 0, 2, 4, 3, 0, 1, 2, 5, 3, 0, 2, 4, 1, 3, 5, 2, 0, 3, 4, 2]

    static func moments(for date: Date) -> [LifeMoment] {
        let day = Calendar.current.component(.day, from: date)
        let month = Calendar.current.component(.month, from: date)
        let count = counts[(day - 1 + month * 3) % counts.count]
        return (0..<count).map { i in
            let (kind, said) = pool[(day * 7 + i * 3 + month) % pool.count]
            return LifeMoment(kind: kind, time: times[(i + day) % times.count], said: said)
        }
        .sorted { times.firstIndex(of: $0.time)! < times.firstIndex(of: $1.time)! }
    }
}

#Preview {
    LifeScreen()
        .environment(GushStore(previewSamples: true))
        .environment(RecordingLibrary())
        .preferredColorScheme(.light)
}
