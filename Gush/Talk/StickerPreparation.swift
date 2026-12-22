import SwiftUI

/** The welcome's first recording being saved: the chest it's kept in, shut and still. */
struct StickerPreparation: View {
    var body: some View {
        VStack(spacing: 24) {
            Canvas { context, size in
                context.translateBy(x: size.width / 2, y: size.height / 2)
                ChestRenderer(.init(), time: 0).draw(context, width: 200)
            }
            .frame(width: 260, height: 240)
            Text("Preparing your sticker…")
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(Gush.ink)
            ProgressView()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(OnboardingPaper.color.ignoresSafeArea())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preparing your sticker…")
    }
}
