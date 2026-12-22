import SwiftUI

/**
 * Pick Gush's icon from Profile. The big icon previews each choice; nothing changes on the Home
 * Screen until "use this icon", which may bring up iOS's own note that the icon changed.
 */
struct AppIconScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var icon = AppIconStyle.current
    @State private var applying = false
    @State private var cannotApply = false

    private let columns = [GridItem(.adaptive(minimum: 76, maximum: 116), spacing: 12)]

    var body: some View {
        JournalPages {
            preview
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } secondary: {
            JournalPage { choices.padding(.vertical, 20) }
                .safeAreaInset(edge: .bottom) { applyButton }
        } compact: {
            ScrollView {
                VStack(spacing: 32) {
                    preview.padding(.top, 24)
                    choices
                }
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom) { applyButton }
        }
        .background(OnboardingPaper.color.ignoresSafeArea())
        .navigationTitle("app icon")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: icon)
        .alert("Couldn’t change the app icon", isPresented: $cannotApply) {
            Button("Try again", action: apply)
            Button("Cancel", role: .cancel) {}
        }
    }

    private var preview: some View {
        VStack(spacing: 8) {
            GushIcon(style: icon, size: 120)
                .shadow(color: Gush.ink.opacity(0.18), radius: 14, y: 8)
                .modifier(Wobble())
                .id(icon)
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            Text("Gush")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Gush.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Gush icon, \(icon.title)")
        .accessibilityIdentifier("selectedAppIcon")
    }

    private var choices: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(AppIconStyle.allCases) { style in
                Button {
                    withAnimation(.spring(duration: 0.35, bounce: 0.3)) { icon = style }
                } label: {
                    GushIcon(style: style, size: 64)
                        .padding(4)
                        .overlay {
                            RoundedRectangle(cornerRadius: 64 * 0.225 + 4, style: .continuous)
                                .strokeBorder(Gush.ink, lineWidth: 2)
                                .opacity(icon == style ? 1 : 0)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(style.title)
                .accessibilityAddTraits(icon == style ? .isSelected : [])
            }
        }
        .padding(.horizontal, 24)
    }

    private var applyButton: some View {
        Button(action: apply) {
            Text("use this icon")
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .tint(Gush.ink)
        .disabled(applying || icon == AppIconStyle.current)
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .frame(maxWidth: 440)
    }

    private func apply() {
        guard !applying else { return }
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.alternateIconName != icon.alternateName else {
            dismiss()
            return
        }
        applying = true
        Task { @MainActor in
            defer { applying = false }
            do {
                try await app.setAlternateIconName(icon.alternateName)
                dismiss()
            } catch {
                cannotApply = true
            }
        }
    }
}
