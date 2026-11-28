import SwiftUI

/**
 * Your stickers: everything you've ever kept, newest first.
 *
 * At the top, this week pressed as a CD cover (the week's stickers on a dark case, "my week")
 * with a share button, the thing worth posting. Then the count of moments, which only ever
 * goes up, and the milestones (kept forever once earned; the next ones show what's left). Then each
 * day as a card with its stickers stuck on loosely. Tap a sticker to see it big and hear it again.
 *
 * Empty (the very first day): one line and the one thing to do, "say it out loud".
 */
struct StickerBook: View {
    @Environment(GushStore.self) private var store
    var onTalk: () -> Void = {}
    @State private var selected: BookSticker?

    var body: some View {
        ScrollView {
            if store.book.isEmpty {
                empty
            } else {
                VStack(alignment: .leading, spacing: 28) {
                    WeekCover(stickers: store.book.flatMap(\.stickers))
                        .padding(.horizontal, 20)
                    count
                        .padding(.horizontal, 24)
                    milestones
                    ForEach(store.book) { day in
                        DayCard(day: day) { selected = $0 }
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .background(Gush.page.ignoresSafeArea())
        .navigationTitle("my stickers")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selected) { sticker in
            StickerDetail(sticker: sticker)
                .presentationDetents([.large])
                .presentationBackground(Gush.page)
        }
    }

    private var count: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(store.moments)")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .contentTransition(.numericText(value: Double(store.moments)))
            Text("moments, said out loud")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var milestones: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("milestones")
                .font(.headline)
                .padding(.horizontal, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(store.milestones) { MilestoneCard(milestone: $0) }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var empty: some View {
        VStack(spacing: 18) {
            StickerView(kind: .candy("first", .blueRaspberry), width: 220, blank: BlankLook())
                .padding(.top, 80)
            Text("your first sticker is one talk away")
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)
            Text("hold to talk, say how your day's going, and it starts here.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            PrimaryButton(title: "say it out loud", systemImage: "mic.fill", action: onTalk)
                .padding(.horizontal, 48)
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
    }
}

/** This week as a CD cover: the week's stickers stuck on a dark case, "my week", a spine. */
struct WeekCover: View {
    let stickers: [BookSticker]
    var showShare = true
    /** SF Rounded for the title, as in the book; the welcome uses SF Pro */
    var rounded = true

    private let spots: [(CGFloat, CGFloat, CGFloat, Double)] = [
        (0.3, 0.42, 0.42, -8), (0.72, 0.36, 0.36, 7), (0.28, 0.66, 0.34, 5),
        (0.7, 0.62, 0.4, -6), (0.5, 0.84, 0.38, -3),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GeometryReader { geo in
                let side = geo.size.width
                ZStack(alignment: .topLeading) {
                    LinearGradient(colors: [Color(white: 0.2), Color(white: 0.11)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(width: side, height: side)
                    ForEach(Array(stickers.prefix(spots.count).enumerated()), id: \.element.id) { i, sticker in
                        let spot = spots[i]
                        StickerView(kind: sticker.kind, width: side * spot.2)
                            .rotationEffect(.degrees(spot.3))
                            .position(x: side * spot.0, y: side * spot.1)
                    }
                    Text("my week")
                        .font(.system(size: side * 0.09, weight: .bold, design: rounded ? .rounded : .default))
                        .foregroundStyle(.white)
                        .padding(.leading, side * 0.1)
                        .padding(.top, side * 0.04)
                    // the jewel case's spine
                    LinearGradient(colors: [.black.opacity(0.35), .black.opacity(0.05)], startPoint: .leading, endPoint: .trailing)
                        .frame(width: side * 0.05)
                }
                .frame(width: side, height: side)
                .clipShape(.rect(cornerRadius: 10))
                .shadow(color: .black.opacity(0.45), radius: 18, y: 12)
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("This week as a CD cover")

            if showShare {
                ShareLink(item: "my week on gush, said out loud", subject: Text("my week")) {
                    Label("share my week", systemImage: "square.and.arrow.up")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
            }
        }
    }
}

/** A milestone: its sticker when earned, its blank and what's left when not. */
private struct MilestoneCard: View {
    let milestone: Milestone

    var body: some View {
        VStack(spacing: 8) {
            StickerView(kind: milestone.sticker, width: 96, blank: milestone.earned ? nil : BlankLook())
                .frame(height: 70)
            Text(milestone.title)
                .font(.subheadline.weight(.bold))
            Text(milestone.detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(width: 128)
        .padding(.vertical, 14)
        .background(Gush.card, in: .rect(cornerRadius: 22))
        .opacity(milestone.earned ? 1 : 0.75)
        .accessibilityElement(children: .combine)
    }
}

/** One day: its title and its stickers stuck on loosely, two to a row. */
private struct DayCard: View {
    let day: BookDay
    let onPick: (BookSticker) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(day.title).font(.title3.weight(.bold))
                Spacer()
                Text(day.stickers.count == 1 ? "1 moment" : "\(day.stickers.count) moments")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            let rows = stride(from: 0, to: day.stickers.count, by: 2).map { Array(day.stickers[$0..<min($0 + 2, day.stickers.count)]) }
            ForEach(Array(rows.enumerated()), id: \.offset) { r, row in
                HStack(spacing: 10) {
                    ForEach(Array(row.enumerated()), id: \.element.id) { c, sticker in
                        Button { onPick(sticker) } label: {
                            VStack(spacing: 6) {
                                StickerView(kind: sticker.kind, width: 140)
                                    .frame(height: 96)
                                    .rotationEffect(.degrees((r + c) % 2 == 0 ? -4 : 4))
                                Text(sticker.time)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(StickerName.words(sticker.kind)), \(sticker.time)")
                    }
                    if row.count == 1 { Spacer().frame(maxWidth: .infinity) }
                }
            }
        }
        .padding(18)
        .background(Gush.card, in: .rect(cornerRadius: 26))
    }
}
