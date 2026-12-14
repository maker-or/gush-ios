import SwiftUI

enum HomeTip: Hashable {
    case ticket, sticker, mic

    var message: String {
        switch self {
        case .ticket: "today, a little at a time."
        case .sticker: "tap one. hear it again."
        case .mic: "something on your mind? hold here."
        }
    }
}

struct HomeTour: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    let targets: [HomeTip: CGRect]
    let finish: () -> Void
    @State private var tip = HomeTip.ticket
    @AccessibilityFocusState private var focused: Bool

    var body: some View {
        GeometryReader { proxy in
            let bounds = proxy.frame(in: .global)
            let target = (targets[tip] ?? .zero)
                .offsetBy(dx: -bounds.minX, dy: -bounds.minY)
                .intersection(CGRect(origin: .zero, size: bounds.size))
            let above = target.midY > bounds.height / 2
            let gap = target.isEmpty ? 0 : above ? bounds.height - target.minY : target.maxY
            ZStack {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .overlay(alignment: .topLeading) {
                        if !target.isEmpty {
                            RoundedRectangle(cornerRadius: tip == .ticket ? 28 : target.width / 2)
                                .frame(width: target.width + 12, height: target.height + 12)
                                .offset(x: target.minX - 6, y: target.minY - 6)
                                .blendMode(.destinationOut)
                        }
                    }
                    .compositingGroup()
                    .accessibilityHidden(true)
                if let panes = proxy.journalPanes(widthClass) {
                    let onFirstPage = panes.first.contains(CGPoint(x: target.midX, y: target.midY))
                    JournalPage { card.padding(.horizontal, 24) }
                        .journalFrame(onFirstPage ? panes.second : panes.first)
                } else {
                    card
                        .padding(.horizontal, 20)
                        .padding(above ? .bottom : .top, gap + 24)
                        .frame(maxWidth: .infinity, maxHeight: .infinity,
                               alignment: target.isEmpty ? .center : above ? .bottom : .top)
                }
            }
        }
        .accessibilityAddTraits(.isModal)
    }

    /** words straight on the dimmed Home, no card: the only things in light are Home's own */
    private var card: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(tip.message)
                .font(.system(.title2, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityFocused($focused)
                .id(tip)
                .transition(.opacity)
                .onAppear { focused = true }
            HStack {
                if tip != .mic {
                    Button("skip", action: finish)
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(minHeight: 44)
                }
                Spacer()
                Button {
                    withAnimation(.easeOut(duration: 0.25)) {
                        switch tip {
                        case .ticket: tip = .sticker
                        case .sticker: tip = .mic
                        case .mic: finish()
                        }
                    }
                } label: {
                    Text(tip == .mic ? "got it" : "next")
                        .padding(.horizontal, 24)
                        .frame(minHeight: 44)
                        .foregroundStyle(.black)
                        .background(.white, in: Capsule())
                }
            }
            .font(.system(.body, weight: .semibold))
            .buttonStyle(.plain)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: 340, alignment: .leading)
        // a feathered shade, not a card, so the words stay clear over a busy sheet
        .background { Color.black.opacity(0.45).padding(-20).blur(radius: 22).accessibilityHidden(true) }
    }
}
