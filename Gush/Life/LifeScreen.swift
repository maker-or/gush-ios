import SwiftUI

/**
 * "your life": Home zoomed out. Every day you've had is a small pile of its stickers, month by
 * month, newest first. Pinch Home together to get here; tap or pinch open a pile to spread that
 * day out; pinch the day together to stack it back. Today's pile is Home, so tapping it goes back.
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
    @State private var pinchFired = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: 3)

    var body: some View {
        ZStack {
            lifePaper.ignoresSafeArea()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    Text("your life")
                        .font(.system(size: 44, weight: .bold))
                        .tracking(-1.6)
                        .foregroundStyle(Gush.ink)
                        .padding(.top, 60)
                        .accessibilityAddTraits(.isHeader)

                    ForEach(months, id: \.start) { month in
                        monthSection(month)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
            .measureScroll(.archiveScroll)
            .scaleEffect(open == nil ? 1 : 1.5)
            .opacity(open == nil ? 1 : 0)
            .allowsHitTesting(open == nil)
            // pinch apart anywhere on the months to go back into today
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        guard open == nil, !pinchFired, value.magnification > 1.3 else { return }
                        pinchFired = true
                        onToday()
                    }
                    .onEnded { _ in pinchFired = false }
            )
            .accessibilityAction(.escape, onToday)

            // a visible way back, for anyone who can't pinch
            if open == nil {
                BackButton(label: "Back to today", action: onToday)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 16)
                    .padding(.top, 4)
                    .transition(.opacity)
                    .zIndex(0.5)
            }

            if let open {
                DayCanvas(day: open, startPicked: showMoment ? 0 : nil) {
                    withAnimation(.spring(duration: 0.45, bounce: 0.15)) { self.open = nil }
                }
                .transition(.scale(scale: 0.35).combined(with: .opacity))
                .zIndex(1)
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: open?.id)
        .onAppear {
            guard showMoment else { return }
            open = months.last?.days.first { $0.moments.count >= 3 }
        }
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

    private func monthSection(_ month: Month) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(Self.monthTitle(month.start))
                .font(.system(size: 34, weight: .medium))
                .tracking(-1.2)
                .foregroundStyle(Gush.ink.opacity(0.4))
                .padding(.top, 18)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(month.days) { day in
                    DayPileCell(day: day) {
                        if day.isToday {
                            onToday()
                        } else if !day.moments.isEmpty {
                            withAnimation(.spring(duration: 0.5, bounce: 0.2)) { open = day }
                        }
                    }
                }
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

/** Plain paper, so the piles are all you see. */
private let lifePaper = OnboardingPaper.color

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

// MARK: - a day's pile, small

/** Where each sticker sits in a pile, as fractions of the pile's width; also its turn and size. */
private let pileSpots: [(dx: CGFloat, dy: CGFloat, rotation: Double, scale: CGFloat)] = [
    (-0.12, -0.11, -10, 1.0),
    (0.13, -0.08, 12, 0.92),
    (0.00, 0.03, 3, 1.04),
    (-0.13, 0.13, -7, 0.94),
    (0.12, 0.14, 9, 0.9),
    (0.02, -0.16, -3, 0.88),
    (-0.02, 0.21, 6, 0.9),
]

private struct DayPileCell: View {
    let day: LifeDay
    let onOpen: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let side = geo.size.width
                ZStack {
                    // Pile positions repeat. Only draw the top sticker in each position.
                    // Opening the day still shows every moment.
                    ForEach(day.moments.indices.suffix(pileSpots.count), id: \.self) { i in
                        let spot = pileSpots[i % pileSpots.count]
                        StickerThumbnail(kind: day.moments[i].kind, width: side * 0.6 * spot.scale)
                            .rotationEffect(.degrees(spot.rotation))
                            .offset(x: spot.dx * side, y: spot.dy * side)
                    }
                }
                .frame(width: side, height: side)
            }
            .aspectRatio(1, contentMode: .fit)

            dateLabel
        }
        .opacity(day.moments.isEmpty ? 0.55 : 1)
        .contentShape(.rect)
        .onTapGesture(perform: onOpen)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(day.isToday || !day.moments.isEmpty ? .isButton : [])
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

/**
 * One day opened up: its stickers fly out of the pile to their own places. Pinch them together
 * to stack them back and return to the months. Tap a sticker and it lifts onto a sheet rising
 * from the bottom, stuck across the sheet's top edge, over what was said and a play button.
 */
private struct DayCanvas: View {
    let day: LifeDay
    var startPicked: Int?
    let onClose: () -> Void

    @State private var spread = false
    @State private var closing = false
    @State private var tilt = Tilt()
    /** the sticker lifted onto the sheet */
    @State private var picked: Int?

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let width = min(size.width * 0.44, 220)
            let sheetTop = size.height * 0.4
            ZStack {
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
                .position(x: size.width / 2, y: size.height * 0.13)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(day.date.formatted(date: .complete, time: .omitted))
                .accessibilityAddTraits(.isHeader)

                // a visible way back to the months, for anyone who can't pinch
                BackButton(label: "Back to your life", action: close)
                    .position(x: 38, y: 26)
                .opacity(picked == nil && !closing ? 1 : 0)
                .animation(.smooth(duration: 0.2), value: picked)

                // dims the day behind the sheet; tap it to put the sticker back
                Color.black.opacity(picked == nil ? 0 : 0.18)
                    .ignoresSafeArea()
                    .allowsHitTesting(picked != nil)
                    .onTapGesture { put() }
                    .zIndex(5)

                if let picked {
                    MomentSheet(moment: day.moments[picked], stickerOverlap: liftedHeight(picked, size) / 2, onClose: put)
                        .frame(height: size.height - sheetTop + geo.safeAreaInsets.bottom)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .offset(y: geo.safeAreaInsets.bottom)
                        .transition(.move(edge: .bottom))
                        .zIndex(6)
                }

                ForEach(Array(day.moments.enumerated()), id: \.offset) { i, moment in
                    let spot = pileSpots[i % pileSpots.count]
                    let to = spreadPoint(i, count: day.moments.count, in: size)
                    let from = CGPoint(x: size.width / 2 + spot.dx * width * 1.6, y: size.height * 0.55 + spot.dy * width * 1.6)
                    let lifted = picked == i
                    StickerView(kind: moment.kind, width: lifted ? liftedWidth(size) : width * spot.scale,
                                lift: lifted ? 0.6 : 0, lighting: tilt)
                        .rotationEffect(.degrees(lifted ? -3 : spread ? spot.rotation * 0.7 : spot.rotation))
                        .position(lifted ? CGPoint(x: size.width / 2, y: sheetTop) : spread ? to : from)
                        .opacity(picked == nil || lifted ? 1 : 0.35)
                        .animation(.spring(duration: 0.55, bounce: 0.3).delay(picked == nil ? Double(i) * 0.04 : 0), value: spread)
                        .animation(.spring(duration: 0.5, bounce: 0.25), value: picked)
                        .zIndex(lifted ? 7 : 0)
                        .onTapGesture { pick(i) }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(moment.time.isEmpty ? moment.kind.key : "\(moment.time), \(moment.kind.key)")
                        .accessibilityAddTraits(.isButton)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .background(lifePaper.ignoresSafeArea())
        .contentShape(.rect)
        .gesture(
            MagnifyGesture()
                .onChanged { value in
                    guard !closing, picked == nil, value.magnification < 0.8 else { return }
                    close()
                }
        )
        .accessibilityAction(.escape) { picked == nil ? close() : put() }
        .sensoryFeedback(.impact(weight: .medium), trigger: closing)
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
        .stickerLighting(tilt, active: !closing && day.moments.contains { $0.kind.usesMetal })
        .task {
            do { try await Task.sleep(for: .seconds(0.12)) } catch { return }
            guard !Task.isCancelled else { return }
            spread = true
            if let startPicked {
                do { try await Task.sleep(for: .seconds(0.8)) } catch { return }
                guard !Task.isCancelled else { return }
                pick(startPicked)
            }
        }
    }

    private func pick(_ i: Int) {
        guard spread, !closing, picked != i else { return }
        withAnimation(.spring(duration: 0.5, bounce: 0.2)) { picked = i }
    }

    private func put() {
        withAnimation(.spring(duration: 0.45, bounce: 0.15)) { picked = nil }
    }

    private func liftedWidth(_ size: CGSize) -> CGFloat { min(size.width * 0.56, 260) }

    private func liftedHeight(_ i: Int, _ size: CGSize) -> CGFloat {
        liftedWidth(size) / StickerArt.shared.aspect(day.moments[i].kind)
    }

    private func close() {
        closing = true
        spread = false
        Task {
            do { try await Task.sleep(for: .seconds(0.4)) } catch { return }
            guard !Task.isCancelled else { return }
            onClose()
        }
    }

    /** Loose two-column places down the page, nudged so it doesn't read as a grid. */
    private func spreadPoint(_ i: Int, count: Int, in size: CGSize) -> CGPoint {
        let rows = max(1, (count + 1) / 2)
        let top = size.height * 0.34
        let bottom = size.height * 0.9
        let rowGap = rows == 1 ? 0 : (bottom - top) / CGFloat(rows - 1)
        let row = i / 2
        let lone = count % 2 == 1 && i == count - 1
        let x: CGFloat = lone ? 0.5 : (i % 2 == 0 ? 0.29 : 0.71)
        let jitter: CGFloat = [0.03, -0.02, 0.025, -0.03, 0.015, -0.01, 0.02][i % 7]
        let y = rows == 1 ? (top + bottom) / 2 : top + rowGap * CGFloat(row)
        return CGPoint(x: size.width * (x + jitter), y: y + (i % 2 == 0 ? -8 : 14))
    }
}

// MARK: - sample past days

enum LifeSample {
    static let pool: [(StickerKind, String)] = [
        (.candy("late pasta"), "pasta at ten at night because why not. no regrets, a little garlic."),
        (.chrome(block: "flat", script: "day 16"), "sixteen days in the new flat. it finally smells like us."),
        (.diecut("I ♥ NO"), "said no to the extra project. felt scary for a minute, then honestly great."),
        (.chrome(block: "cafe", script: "with dad"), "dad tried oat milk. he will not be trying it again. we laughed so hard."),
        (.label("best day|ever"), "got the call. i got it. best day ever, no notes."),
        (.diecut("I ♥ GUSH"), "told everyone about it at dinner. couldn't stop talking."),
        (.candy("waitlist"), "joined the pottery waitlist. future me is going to thank me."),
        (.pixel("brb!"), "stepped out of the meeting to breathe for five minutes. needed that."),
        (.badge("so good"), "the dumplings from the place near the station. so good i went back for more."),
        (.candy("car cry"), "cried in the car before work. the good kind. that song came on and it just happened."),
        (.label("window|seat"), "got the window seat on the train and watched the fields go gold."),
        (.collage("forever|young"), "found old photos of us at nineteen. we looked so young and so sure."),
        (.disc("weird huh?"), "ran into my old teacher at the supermarket. she remembered my name. weird, huh?"),
        (.texts("omw|k"), "sam texted omw and then was forty minutes late. classic sam."),
        (.arcade("high|score"), "beat my own record on the morning run. legs are jelly but i'm proud."),
        (.candy("golden hour"), "walked home at golden hour and everything looked like a film."),
        (.chrome(block: "rain", script: "again"), "rain again. stayed in, made soup, called mum. not a bad day."),
        (.label("so much|sun"), "walked the long way. it was so sunny i forgot my headphones were off."),
        (.pixel("yay!"), "the plant i thought was dead has a new leaf. yay!"),
        (.diecut("I ♥ SUN"), "first warm morning in weeks. coffee on the step, eyes closed."),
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
