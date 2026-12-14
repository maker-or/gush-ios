import SwiftUI

/**
 * Home's controls, made of Gush's own stuff instead of system glass: puffy, lit from the top-left
 * like the stickers, with chunky compressed numbers. White pieces sit on the sky for navigation;
 * the frosted white orb with its machined CM-15 style mic is the one you hold to talk.
 */
enum Puffy {
    /** heavy, narrow digits and words, so a count reads at a glance */
    static func chunky(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed)
    }

    static let orbTop = Color(red: 0.74, green: 0.69, blue: 0.99)
    static let orbMid = Gush.glassViolet
    static let orbDeep = Color(red: 0.33, green: 0.23, blue: 0.70)
    static let gold = Color(red: 1.0, green: 0.80, blue: 0.22)
    static let goldDeep = Color(red: 0.86, green: 0.55, blue: 0.06)
}

/** a white, pillowy surface: brighter on top, a soft rim, a short shadow under it */
struct PuffySurface<S: InsettableShape>: View {
    var shape: S
    var tint: Color = .white

    var body: some View {
        shape
            .fill(LinearGradient(colors: [tint, tint.mix(with: Color(red: 0.86, green: 0.84, blue: 0.95), by: 0.55)],
                                 startPoint: .top, endPoint: .bottom))
            .overlay {
                shape.strokeBorder(LinearGradient(colors: [.white, .white.opacity(0.1)], startPoint: .top, endPoint: .bottom),
                                   lineWidth: 1.5)
            }
            .shadow(color: Color(red: 0.32, green: 0.24, blue: 0.62).opacity(0.18), radius: 6, y: 4)
            .shadow(color: .black.opacity(0.06), radius: 1, y: 1)
    }
}

/** squishes on press, like everything else you touch in Gush */
struct SquishStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(duration: 0.28, bounce: 0.5), value: configuration.isPressed)
    }
}

/** a round white nav button holding one of Gush's drawn icons or a letter */
struct PuffyCircleButton<Content: View>: View {
    let label: String
    var size: CGFloat = 46
    let action: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        Button(action: action) {
            content
                .frame(width: size, height: size)
                .background { PuffySurface(shape: Circle()) }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Circle())
        }
        .buttonStyle(SquishStyle())
        .accessibilityLabel(label)
    }
}

/** the ticket streak: a little golden stub, and the count stamped beside it */
struct TicketStub: View {
    let count: Int

    var body: some View {
        HStack(spacing: 7) {
            StubGlyph()
                .frame(width: 26, height: 18)
                .rotationEffect(.degrees(-8))
            Text(count, format: .number)
                .font(Puffy.chunky(24))
                .monospacedDigit()
                .foregroundStyle(Gush.ink)
                .contentTransition(.numericText(value: Double(count)))
        }
        .fixedSize()
        .padding(.leading, 12)
        .padding(.trailing, 14)
        .frame(height: 44)
        .background { PuffySurface(shape: Capsule()) }
    }
}

/** a ticket in miniature: gold, bitten at both ends, a dotted tear line */
struct StubGlyph: View {
    var body: some View {
        Canvas { gc, size in
            let w = size.width, h = size.height, bite = h * 0.22
            var stub = Path()
            stub.addRoundedRect(in: CGRect(origin: .zero, size: size), cornerSize: CGSize(width: 3.5, height: 3.5))
            let bites = Path { p in
                p.addEllipse(in: CGRect(x: -bite, y: h / 2 - bite, width: bite * 2, height: bite * 2))
                p.addEllipse(in: CGRect(x: w - bite, y: h / 2 - bite, width: bite * 2, height: bite * 2))
            }
            let shape = stub.subtracting(bites)
            gc.fill(shape, with: .linearGradient(Gradient(colors: [Puffy.gold, Puffy.goldDeep]),
                                                 startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            gc.stroke(shape, with: .color(Puffy.goldDeep.opacity(0.9)), lineWidth: 1)
            var tear = Path()
            tear.move(to: CGPoint(x: w * 0.66, y: 3))
            tear.addLine(to: CGPoint(x: w * 0.66, y: h - 3))
            gc.stroke(tear, with: .color(.white.opacity(0.9)),
                      style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [0.1, 3]))
            // a shine across the top
            let shine = Path(roundedRect: CGRect(x: 4, y: 2.5, width: w * 0.42, height: 2.4), cornerRadius: 1.2)
            gc.fill(shine, with: .color(.white.opacity(0.65)))
        }
        .accessibilityHidden(true)
    }
}

/**
 * The mic, after Bump's "Chats" button: a creamy, frosted white disc with a Teenage Engineering
 * CM-15 inspired 3D machined aluminum microphone (violet perforated capsule, anodized side wheel,
 * and kickstand) floating over a soft violet glow on the disc.
 */
struct MicOrb: View {
    static let diameter: CGFloat = 80

    var size: CGFloat = MicOrb.diameter
    /** 0…1 while holding: soft violet rises in the disc as the mic charges up */
    var progress: CGFloat = 0

    private static let lit = Color(red: 0.76, green: 0.69, blue: 1.0)
    private static let bodyColor = Color(red: 0.47, green: 0.31, blue: 0.97)
    private static let deep = Color(red: 0.24, green: 0.12, blue: 0.70)

    var body: some View {
        let clamped = min(max(progress, 0), 1)
        ZStack {
            // Soft frosted white cushion: creamy pure white core, gentle translucent rim
            Circle()
                .fill(.ultraThinMaterial)
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: .white.opacity(0.99), location: 0.0),
                            .init(color: .white.opacity(0.95), location: 0.72),
                            .init(color: Color(red: 0.98, green: 0.97, blue: 1.0).opacity(0.84), location: 1.0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.5
                    )
                )

            // Hold-to-talk rising violet fill with a soft luminous meniscus
            if clamped > 0.001 {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Self.lit.opacity(0.24), Self.bodyColor.opacity(0.22)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(Self.lit.opacity(0.35))
                            .frame(height: 2.5)
                            .blur(radius: 1.5)
                            .offset(y: -(size * clamped - 1.5))
                    }
                    .mask(alignment: .bottom) {
                        Rectangle().frame(height: size * clamped)
                    }
            }

            // Soft violet ambient bounce light cast onto the white disc beneath the mic
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Self.bodyColor.opacity(0.30 + 0.20 * clamped),
                            Self.lit.opacity(0.14 + 0.12 * clamped),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.34
                    )
                )
                .frame(width: size * 0.62, height: size * 0.56)
                .blur(radius: size * 0.09)
                .offset(y: size * 0.04)

            // Crisp top-left white rim sheen so the orb reads softly lifted off the sheet
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.25
                )

            // 3D ray-marched machined aluminum & violet capsule microphone
            Rectangle()
                .fill(.white)
                .frame(width: size, height: size)
                .colorEffect(
                    ShaderLibrary.micGlyph(
                        .float2(Float(size), Float(size)),
                        .float(Float(clamped))
                    )
                )
                .shadow(color: Self.deep.opacity(0.22), radius: size * 0.055, x: size * 0.02, y: size * 0.045)
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .shadow(color: Color(red: 0.30, green: 0.22, blue: 0.64).opacity(0.16), radius: 14, y: 6)
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 24) {
        MicOrb()
        MicOrb(progress: 0.6)
    }
    .padding(36)
    .background(Color(red: 0.94, green: 0.93, blue: 0.97))
}
