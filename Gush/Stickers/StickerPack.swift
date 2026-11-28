import SwiftUI

/// A retail sleeve with a printed header and a clear plastic window.
struct StickerPack: View {
    static let aspect: CGFloat = 0.74

    let width: CGFloat
    var readyAt: String?
    var lift: CGFloat = 0

    private var isReady: Bool { readyAt == nil }
    private let ink = Color(white: 0.07)
    private let yellow = Color(red: 1, green: 0.85, blue: 0.08)

    var body: some View {
        let height = width / Self.aspect
        VStack(spacing: 0) {
            header
                .frame(height: height * 0.20)
            ZStack(alignment: .bottom) {
                LinearGradient(
                    colors: [.white.opacity(0.53), .white.opacity(0.24), .white.opacity(0.43)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                if !isReady {
                    Color.black.opacity(0.27)
                }
                reflections
                status
                    .padding(.horizontal, width * 0.10)
                    .padding(.bottom, width * 0.10)
            }
            .frame(height: height * 0.80)
            .clipped()
            .overlay {
                Rectangle().strokeBorder(ink, lineWidth: width * 0.035)
            }
        }
        .frame(width: width, height: height)
        .contentShape(.rect)
        .shadow(color: .black.opacity(0.27), radius: width * (0.028 + lift * 0.03),
                y: width * (0.032 + lift * 0.04))
    }

    private var header: some View {
        Rectangle()
            .fill(isReady ? yellow : Color(white: 0.58))
            .overlay(alignment: .top) {
                Circle()
                    .fill(.black)
                    .frame(width: width * 0.059)
                    .padding(.top, width * 0.042)
                    .blendMode(.destinationOut)
            }
            .compositingGroup()
            .overlay {
                HStack {
                    Text("GUSH")
                        .font(.system(size: width * 0.15, weight: .black))
                        .tracking(-width * 0.008)
                        .foregroundStyle(ink)
                    Spacer(minLength: width * 0.10)
                    barcode
                        .frame(width: width * 0.28, height: width * 0.12)
                        .padding(width * 0.012)
                        .background(Color(white: 0.96))
                }
                .padding(.horizontal, width * 0.055)
                .padding(.top, width * 0.036)
            }
            .overlay {
                Rectangle().strokeBorder(ink.opacity(0.4), lineWidth: width * 0.009)
            }
            .accessibilityHidden(true)
    }

    private var barcode: some View {
        Canvas { context, size in
            let bars = [2, 1, 3, 1, 1, 2, 1, 3, 2, 1, 2, 3, 1, 2, 1]
            let unit = size.width / CGFloat(bars.reduce(0, +) + bars.count - 1)
            var x: CGFloat = 0
            var path = Path()
            for bar in bars {
                let thickness = CGFloat(bar) * unit
                path.addRect(CGRect(x: x, y: 0, width: thickness, height: size.height))
                x += thickness + unit
            }
            context.fill(path, with: .color(ink))
        }
    }

    private var reflections: some View {
        Canvas { context, size in
            let crease = Path { path in
                path.move(to: CGPoint(x: size.width * 0.30, y: 0))
                path.addQuadCurve(to: CGPoint(x: size.width * 0.12, y: size.height * 0.61),
                                  control: CGPoint(x: size.width * 0.09, y: size.height * 0.41))
                path.move(to: CGPoint(x: size.width * 0.96, y: size.height * 0.27))
                path.addQuadCurve(to: CGPoint(x: size.width * 0.42, y: size.height),
                                  control: CGPoint(x: size.width * 0.66, y: size.height * 0.52))
            }
            context.stroke(crease, with: .color(.white.opacity(0.55)),
                           style: StrokeStyle(lineWidth: width * 0.014, lineCap: .round))
        }
        .accessibilityHidden(true)
    }

    private var status: some View {
        Group {
            if let readyAt {
                Label(readyAt, systemImage: "lock.fill")
            } else {
                Label("Reveal", systemImage: "arrow.up.right")
            }
        }
        .font(.system(size: min(22, width * 0.122), weight: .bold, design: .rounded))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .foregroundStyle(isReady ? yellow : .white)
        .padding(.horizontal, width * 0.075)
        .padding(.vertical, width * 0.045)
        .background(ink, in: Capsule())
    }
}
