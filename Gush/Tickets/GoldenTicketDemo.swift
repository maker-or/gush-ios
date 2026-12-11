import SwiftUI

struct GoldenTicketDemo: View {
    @Environment(\.dismiss) private var dismiss
    @State private var goal = 5
    @State private var completed = 0
    @State private var claimedAt: Date?
    @State private var claimFinished = false
    private let date = Date.now

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                GoldenTicketView(date: date, goal: goal, completed: completed, claimedAt: claimedAt) {
                    claimFinished = true
                }
                .frame(maxWidth: 324)
                .accessibilityIdentifier("goldenTicketDemoTicket")
                .padding(.vertical, 55)

                VStack(spacing: 14) {
                    Stepper(value: goalSelection, in: 1...10) {
                        Text(goal == 1 ? "Daily goal · 1 talk" : "Daily goal · \(goal) talks")
                            .font(.subheadline.weight(.semibold))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.49), in: RoundedRectangle(cornerRadius: 19))

                    Button(action: logTalk) {
                        Label("Log a talk", systemImage: "waveform")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .foregroundStyle(.white)
                            .background(TicketTokens.demoInk, in: Capsule())
                            .opacity(completed == goal ? 0.46 : 1)
                    }
                    .buttonStyle(.plain)
                    .disabled(completed == goal)

                    Button("Reset ticket", action: reset)
                        .font(.subheadline.weight(.semibold))
                        .opacity(claimFinished ? 1 : 0)
                        .disabled(!claimFinished)
                        .accessibilityHidden(!claimFinished)
                }
                .frame(maxWidth: 324)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .scrollBounceBehavior(.basedOnSize)
        .foregroundStyle(TicketTokens.demoInk)
        .tint(TicketTokens.demoInk)
        .background { TicketDemoSky().ignoresSafeArea() }
    }

    private var header: some View {
        VStack(spacing: 8) {
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.49), in: Capsule())
            }
            Text("Golden Ticket")
                .font(.system(.largeTitle, design: .serif, weight: .bold))
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: 420)
    }

    private var goalSelection: Binding<Int> {
        Binding(get: { goal }, set: {
            goal = $0
            reset()
        })
    }

    private func logTalk() {
        guard completed < goal else { return }
        completed += 1
        if completed == goal { claimedAt = .now }
    }

    private func reset() {
        completed = 0
        claimedAt = nil
        claimFinished = false
    }
}

private struct TicketDemoSky: View {
    var body: some View {
        LinearGradient(colors: TicketTokens.sky, startPoint: .top, endPoint: .bottom)
            .overlay {
                GeometryReader { proxy in
                    Image(decorative: "LavenderSky")
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                        .saturation(0)
                        .opacity(0.44)
                        .blendMode(.screen)
                        .mask {
                            LinearGradient(colors: [.black, .black, .clear],
                                           startPoint: .top, endPoint: .bottom)
                        }
                }
            }
            .accessibilityHidden(true)
    }
}

#if DEBUG
private struct TicketPreviewGallery: View {
    let style: TicketStyle
    let width: CGFloat
    private let date = Date(timeIntervalSince1970: 1_796_938_920) // December 10, 2026 in the preview's time zone
    private let timeZone = TimeZone(secondsFromGMT: 0) ?? .current

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            Grid(horizontalSpacing: 22, verticalSpacing: 30) {
                ForEach([1, 5, 10], id: \.self) { goal in
                    GridRow {
                        ticket(goal: goal, completed: 0)
                        if goal > 1 { ticket(goal: goal, completed: goal / 2) }
                        else { Color.clear.frame(width: width, height: width * 0.55) }
                        ticket(goal: goal, completed: goal)
                    }
                }
            }
            .padding(24)
        }
        .environment(\.locale, Locale(identifier: "en_GB"))
        .environment(\.timeZone, timeZone)
    }

    private func ticket(goal: Int, completed: Int) -> some View {
        GoldenTicketView(date: date, goal: goal, completed: completed, claimedAt: completed == goal ? date : nil,
                         style: style)
            .frame(width: width)
    }
}

#Preview("Hero · Light") {
    GoldenTicketDemo().preferredColorScheme(.light)
}

#Preview("Hero · All States") {
    TicketPreviewGallery(style: .hero, width: 300)
        .environment(\.ticketPreviewReduceMotion, true)
}

#Preview("Hero · Dark & Reduce Motion") {
    GoldenTicketDemo()
        .environment(\.ticketPreviewReduceMotion, true)
        .preferredColorScheme(.dark)
}

#Preview("Collection · All States") {
    TicketPreviewGallery(style: .collection, width: 144)
}

#Preview("Mini · All States") {
    TicketPreviewGallery(style: .mini, width: 82).preferredColorScheme(.dark)
}
#endif
