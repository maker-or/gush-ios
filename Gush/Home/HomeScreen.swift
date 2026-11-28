import SwiftUI

/// The day’s sticker canvas. Swipe the date or hold and drag a sticker.
private struct Place {
    /** centre, as fractions of the sheet's width (y runs past 1: the sheet is 1.6 times taller than wide) */
    let x: CGFloat
    let y: CGFloat
    /** width, as a fraction of the sheet's */
    let width: CGFloat
    let rotation: Double
}

private let sheetAspect: CGFloat = 1.65

/** Where each slot sits, by slot ID. */
private let places: [Int: Place] = [
    0: Place(x: 0.67, y: 0.40, width: 0.49, rotation: 12),
    2: Place(x: 0.37, y: 0.76, width: 0.31, rotation: -9),
    3: Place(x: 0.27, y: 0.72, width: 0.46, rotation: -17),
    4: Place(x: 0.2, y: 1.08, width: 0.3, rotation: -9),
    5: Place(x: 0.73, y: 1.18, width: 0.25, rotation: -10),
    6: Place(x: 0.83, y: 1.18, width: 0.27, rotation: 11),
    7: Place(x: 0.25, y: 1.39, width: 0.39, rotation: -8),
    8: Place(x: 0.7, y: 1.44, width: 0.44, rotation: 6),
]

struct HomeScreen: View {
    @Environment(GushStore.self) private var store
    @Binding var surface: HomeSurface
    @Binding var matColor: Int
    var onTalk: () -> Void = {}
    var onOpen: (DaySlot) -> Void = { _ in }
    var onSticker: (DaySlot) -> Void = { _ in }
    var onBook: () -> Void = {}
    var onProfile: () -> Void = {}

    @State private var showingSurfaces = false
    @State private var tilt = Tilt()
    /** where stickers have been moved to, as fractions of the canvas (missing: where they start) */
    @State private var moved: [Int: CGPoint] = [:]
    @State private var held: Int?
    @State private var front: Int?
    @State private var dragStart: CGPoint?
    @State private var talking = false
    @State private var toast: String?
    @Environment(\.scenePhase) private var scenePhase

    private var art: StickerArt { .shared }

    private var ids: [Int] { store.slots.filter { $0.state != .empty }.map(\.id) }
    private var skyInk: Color { Color(red: 0.79, green: 0.91, blue: 1) }
    private var skyFooter: Color { Color(red: 0.55, green: 0.67, blue: 0.75) }
    private var footerColor: Color { surface == .sky ? skyFooter : MatColor.color(matColor) }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let canvas = geo.size
                let sheetWidth = min(480, canvas.width, canvas.height / sheetAspect)
                let sheetLeft = (canvas.width - sheetWidth) / 2
                let layout = Dictionary(uniqueKeysWithValues: ids.map { ($0, placement(for: $0, sheetWidth: sheetWidth, sheetLeft: sheetLeft, canvas: canvas)) })
                let centers = currentCenters(layout, canvas: canvas)

                ZStack(alignment: .topLeading) {
                    ForEach(ids, id: \.self) { id in
                        let place = places[id]!
                        piece(id, size: layout[id]!.size)
                            .scaleEffect(held == id ? 1.08 : 1)
                            .rotationEffect(.degrees(place.rotation))
                            .position(centers[id]!)
                            .animation(held == id ? nil : .spring(duration: 0.45, bounce: 0.25), value: centers[id]!)
                            .animation(.spring(duration: 0.3, bounce: 0.4), value: held == id)
                            .zIndex(held == id || front == id ? 1 : 0)
                            .onTapGesture { tap(id) }
                            .gesture(drag(id, layout: layout, canvas: canvas))
                    }

                    SheetDate(sheetWidth: sheetWidth)
                        .foregroundStyle(surface == .sky ? skyInk : .primary)
                        .offset(x: sheetLeft + sheetWidth * 0.025, y: 4)
                        .zIndex(2)

                    HomeActions(
                        surface: surface, onSurface: { showingSurfaces = true },
                        onBook: onBook, onProfile: onProfile
                    )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 22)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .zIndex(2)
                }
                .frame(width: canvas.width, height: canvas.height, alignment: .topLeading)
                .background {
                    HomeSurfaceBackground(surface: surface, matColor: matColor)
                        .layerEffect(
                            ShaderLibrary.matFadeBlur(.boundingRect, .float2(1, 0)),
                            maxSampleOffset: CGSize(width: 12, height: 0),
                            isEnabled: surface == .mat
                        )
                        .layerEffect(
                            ShaderLibrary.matFadeBlur(.boundingRect, .float2(0, 1)),
                            maxSampleOffset: CGSize(width: 0, height: 12),
                            isEnabled: surface == .mat
                        )
                        .overlay {
                            if surface == .sky {
                                LinearGradient(
                                    stops: [
                                        .init(color: Color(red: 0.16, green: 0.32, blue: 0.46).opacity(0.43), location: 0),
                                        .init(color: Color(red: 0.16, green: 0.32, blue: 0.46).opacity(0.30), location: 0.66),
                                        .init(color: skyFooter, location: 0.99)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            } else {
                                LinearGradient(
                                    stops: [
                                        .init(color: footerColor.opacity(0), location: 0.81),
                                        .init(color: footerColor, location: 0.99)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            }
                        }
                        .clipped()
                        .ignoresSafeArea(edges: .top)
                }
            }
            .overlay(alignment: .top) {
                if let toast {
                    Text(toast)
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .glassEffect(.regular, in: .capsule)
                        .padding(.top, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }

            DayHeading(text: store.question)
                .padding(.horizontal, 24)
                .padding(.top, 4)

            TalkButton(pressing: $talking, onTalk: onTalk)
                .padding(.horizontal, 38)
                .padding(.vertical, 8)

        }
        .background {
            footerColor.ignoresSafeArea()
        }
        .sheet(isPresented: $showingSurfaces) {
            HomeSurfacePicker(selection: $surface, matColor: $matColor)
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: held) { _, now in now != nil }
        .onAppear { tilt.start() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { tilt.start() } else { tilt.stop() }
        }
    }

    // MARK: - the pieces

    private struct Placement {
        let size: CGSize
        /** half the rotated box, for keeping clear of the edges and of each other */
        let extent: CGSize
        let start: CGPoint
    }

    private func slot(_ id: Int) -> DaySlot? { store.slots.first { $0.id == id } }

    private func placement(for id: Int, sheetWidth: CGFloat, sheetLeft: CGFloat, canvas: CGSize) -> Placement {
        let place = places[id]!
        let width = sheetWidth * place.width
        let aspect: CGFloat
        if let slot = slot(id) {
            switch slot.state {
            case .open: aspect = art.aspect(slot.kind)
            case .empty: aspect = art.aspect(slot.kind, blank: true)
            case .sealed: aspect = WaitingStickerFrame.aspect
            case .ready: aspect = art.aspect(ComingSoonSticker.kind)
            }
        } else {
            aspect = 1
        }
        let size = CGSize(width: width, height: width / aspect)
        let angle = place.rotation * .pi / 180
        let extent = CGSize(
            width: min((abs(cos(angle)) * size.width + abs(sin(angle)) * size.height) / 2, canvas.width / 2),
            height: min((abs(sin(angle)) * size.width + abs(cos(angle)) * size.height) / 2, canvas.height / 2)
        )
        return Placement(size: size, extent: extent, start: CGPoint(x: sheetLeft + place.x * sheetWidth, y: place.y * sheetWidth))
    }

    private func currentCenters(_ layout: [Int: Placement], canvas: CGSize) -> [Int: CGPoint] {
        var out: [Int: CGPoint] = [:]
        for (id, p) in layout {
            let at = moved[id].map { CGPoint(x: $0.x * canvas.width, y: $0.y * canvas.height) } ?? p.start
            out[id] = StickerCollision.constrain(at, p.extent, canvas)
        }
        return out
    }

    @ViewBuilder
    private func piece(_ id: Int, size: CGSize) -> some View {
        let lift: CGFloat = held == id ? 1 : 0
        if let slot = slot(id) {
            SlotView(slot: slot, width: size.width, lift: lift, tilt: tilt) {
                Sound.tick.play(volume: 0.35)
                onOpen(slot)
            }
        }
    }

    /** Show an opened sticker or say when a pending sticker will be ready. */
    private func tap(_ id: Int) {
        guard let slot = slot(id) else { return }
        switch slot.state {
        case .ready, .empty:
            return
        case .open:
            onSticker(slot)
        case let .sealed(readyAt, _):
            show("being made · ready at \(readyAt)")
        }
        Sound.tick.play(volume: 0.35)
    }

    private func show(_ message: String) {
        withAnimation(.snappy) { toast = message }
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            if toast == message { withAnimation(.smooth) { toast = nil } }
        }
    }

    /** Press and hold to pick a sticker up, then drag it; stickers it covers hop out of the way. */
    private func drag(_ id: Int, layout: [Int: Placement], canvas: CGSize) -> some Gesture {
        LongPressGesture(minimumDuration: 0.3)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .onChanged { value in
                guard case let .second(true, drag) = value else { return }
                if held != id {
                    held = id
                    front = id
                    dragStart = currentCenters(layout, canvas: canvas)[id]
                }
                guard let drag, let start = dragStart else { return }
                let order = Array(layout.keys)
                let current = currentCenters(layout, canvas: canvas)
                var centers = order.map { current[$0]! }
                let before = centers
                let i = order.firstIndex(of: id)!
                centers[i] = StickerCollision.constrain(
                    CGPoint(x: start.x + drag.translation.width, y: start.y + drag.translation.height),
                    layout[id]!.extent, canvas
                )
                StickerCollision.moveOverlapping(&centers, extents: order.map { layout[$0]!.extent }, held: i, canvas: canvas, gap: 6)
                for (j, center) in centers.enumerated() where center != before[j] {
                    moved[order[j]] = CGPoint(x: center.x / canvas.width, y: center.y / canvas.height)
                }
            }
            .onEnded { _ in
                if held != nil { Sound.pop.play(volume: 0.5) }
                held = nil
                dragStart = nil
            }
    }
}

/** One place on the sheet, in whatever state it's in, with its little label. */
private struct SlotView: View {
    let slot: DaySlot
    let width: CGFloat
    let lift: CGFloat
    let tilt: Tilt

    let onReveal: () -> Void

    var body: some View {
        switch slot.state {
        case let .open(at):
            StickerView(kind: slot.kind, width: width, tilt: tilt.lean, lift: lift)
                .accessibilityLabel("\(slot.kind.key), \(at)")
        case .ready:
            Button(action: onReveal) {
                ComingSoonSticker(width: width, lift: lift)
                    .overlay(alignment: .bottomTrailing) {
                        Label("Reveal", systemImage: "arrow.up.right")
                            .font(.system(size: min(13, width * 0.09), weight: .bold, design: .rounded))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .foregroundStyle(.white)
                            .background(.black, in: .capsule)
                            .offset(y: 4)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Reveal \(slot.moment) sticker")
        case let .sealed(readyAt, fill):
            WaitingStickerFrame(width: width, fill: fill, readyAt: readyAt)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(slot.moment) sticker, being made, ready at \(readyAt)")
        case .empty:
            EmptyView()
        }
    }
}

/**
 * The day's question, just above "hold to talk": the button is how you answer it. General on the
 * first day; this is where the on-device model's personal line goes once there are recordings to
 * go on ("how did lunch with sam go?"), rewritten after each one.
 */
private struct DayHeading: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.title3.weight(.semibold))
            .foregroundStyle(.primary.opacity(0.85))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .frame(maxWidth: .infinity)
            .contentTransition(.opacity)
            .animation(.smooth(duration: 0.5), value: text)
            .accessibilityAddTraits(.isHeader)
    }
}

struct ComingSoonSticker: View {
    static let kind = StickerKind.chrome(block: "coming", script: "soon")

    let width: CGFloat
    var lift: CGFloat = 0

    var body: some View {
        StickerView(kind: Self.kind, width: width, lift: lift)
    }
}

private struct WaitingStickerFrame: View {
    static let aspect: CGFloat = 0.88

    let width: CGFloat
    let fill: Double
    let readyAt: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width * 0.15)
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Color(white: 0.10).opacity(0.42)
                Rectangle()
                    .fill(Color(red: 0.70, green: 0.83, blue: 0.91).opacity(0.46))
                    .frame(height: geometry.size.height * min(max(fill, 0), 1))
                Text(readyAt)
                    .font(.system(size: min(12, width * 0.13), weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(.black.opacity(0.60), in: .capsule)
                    .padding(.bottom, width * 0.10)
            }
        }
        .clipShape(shape)
        .overlay { shape.strokeBorder(Color(white: 0.08), lineWidth: width * 0.068) }
        .frame(width: width, height: width / Self.aspect)
    }
}

/**
 * Your stickers and your profile, top right: one Liquid Glass pill holding both, like the grouped
 * toolbar buttons in Photos and Mail. Each half is its own button and reacts on its own.
 */
private struct HomeActions: View {
    let surface: HomeSurface
    let onSurface: () -> Void
    let onBook: () -> Void
    let onProfile: () -> Void
    @Namespace private var glass

    var body: some View {
        HStack(spacing: 8) {
            button("Home surface", symbol: "square.stack", action: onSurface)
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityValue(surface.title)
            GlassEffectContainer {
                HStack(spacing: 0) {
                    button("My stickers", symbol: "star.square.on.square", action: onBook)
                        .glassEffect(.regular.interactive(), in: .capsule)
                        .glassEffectUnion(id: "actions", namespace: glass)
                    button("My profile", symbol: "person.crop.circle", action: onProfile)
                        .glassEffect(.regular.interactive(), in: .capsule)
                        .glassEffectUnion(id: "actions", namespace: glass)
                }
            }
        }
    }

    private func button(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button {
            Sound.tick.play(volume: 0.35)
            action()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 52, height: 52)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

#Preview {
    HomeScreen(surface: .constant(.mat), matColor: .constant(MatColor.green))
        .environment(GushStore())
        .preferredColorScheme(.light)
}
