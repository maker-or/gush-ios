import ImageIO
import SwiftUI

struct StickerPreparation: View {
    let start: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.conservePower) private var conservePower
    @State private var revealed = false
    @State private var frames: [CGImage] = []

    var body: some View {
        ZStack {
            if !revealed {
                ProgressView().controlSize(.large)
            }
            VStack(spacing: 28) {
                if let first = frames.first {
                    // The supplied GIF has 18 evenly spaced frames at 10 fps.
                    TimelineView(.animation(minimumInterval: 0.1, paused: reduceMotion || conservePower)) { clock in
                        let tick = Int(max(0, clock.date.timeIntervalSince(start)) * 10)
                        let frame = reduceMotion || conservePower ? first : frames[tick % frames.count]
                        Image(decorative: frame, scale: 1)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                    .frame(maxWidth: 540)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                } else {
                    ProgressView()
                }
                Text("Preparing your sticker…")
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                    .foregroundStyle(Gush.ink)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(OnboardingPaper.color)
            .mask {
                GeometryReader { geo in
                    let diameter = hypot(geo.size.width, geo.size.height)
                    Circle()
                        .frame(width: diameter, height: diameter)
                        .scaleEffect(revealed ? 1 : 0)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preparing your sticker…")
        .task {
            let still = reduceMotion || conservePower
            frames = await Self.loadFrames(still: still)
            guard !Task.isCancelled else { return }
            if !still {
                do { try await Task.sleep(for: .milliseconds(180)) } catch { return }
            }
            withAnimation(still ? nil : .easeInOut(duration: 0.35)) { revealed = true }
        }
    }

    @concurrent private static func loadFrames(still: Bool) async -> [CGImage] {
        guard let url = Bundle.main.url(forResource: "PotionMaster", withExtension: "gif"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return [] }
        let count = still ? 1 : CGImageSourceGetCount(source)
        return (0..<count).compactMap {
            CGImageSourceCreateImageAtIndex(source, $0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary)
        }
    }
}
