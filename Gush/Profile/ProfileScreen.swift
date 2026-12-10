import SwiftUI

/**
 * Your profile: your name on a candy sticker, then the settings that matter: the theme (White,
 * Dark or Sky, followed by every screen), which moments you get a nudge for, personal nudges
 * (written on your phone, never sent anywhere), keeping private things off the lock screen, and
 * your free week with its exact dates. The nudge and plan sections are still prototypes.
 */
struct ProfileScreen: View {
    @Environment(GushStore.self) private var store
    @AppStorage(HomeSurface.storageKey) private var theme: HomeSurface = .white
    var onReplayOnboarding: () -> Void = {}
    var onStates: () -> Void = {}

    @State private var nudges: Set<String> = ["morning", "lunch", "evening"]
    @State private var personal = true
    @State private var lockScreen = true
    @State private var editingName = false

    private let moments = ["morning", "commute", "lunch", "after work", "evening", "before bed"]

    var body: some View {
        @Bindable var store = store
        List {
            Section {
                header
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
            }

            Section {
                HStack(spacing: 0) {
                    ForEach(HomeSurface.allCases) { option in
                        themeOption(option)
                    }
                }
                .padding(.vertical, 6)
            } header: {
                Text("theme")
            } footer: {
                Text("sets your home and every screen in the app.")
            }

            Section {
                ForEach(moments, id: \.self) { moment in
                    Toggle(moment, isOn: Binding(
                        get: { nudges.contains(moment) },
                        set: { on in if on { nudges.insert(moment) } else { nudges.remove(moment) } }
                    ))
                }
            } header: {
                Text("nudge me at")
            } footer: {
                Text("a gentle nudge for each moment you pick. skip any of them, any day; nothing is lost.")
            }

            Section {
                Toggle(isOn: $personal) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("personal nudges")
                        Text("written on your phone from what you said. never sent anywhere.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Toggle(isOn: $lockScreen) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("keep it private on the lock screen")
                        Text("anything personal only shows once your phone is unlocked.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("nudges")
            }

            Section("your plan") {
                LabeledContent("free week", value: "ends \(Self.date(6))")
                LabeledContent("then", value: "$4.99 a week from \(Self.date(7))")
                LabeledContent("reminder", value: "we'll tell you on \(Self.date(6))")
            }

            Section {
                Toggle("Show test stickers", isOn: $store.showTestData)
                    .accessibilityIdentifier("showTestStickers")
                Button("watch the welcome again", action: onReplayOnboarding)
                Button("every screen and state", action: onStates)
            } header: {
                Text("for looking around")
            } footer: {
                // the build on TestFlight, so anyone reporting a problem can say which one they're on
                Text(Self.version)
                    .monospacedDigit()
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                    .textSelection(.enabled)
                    .accessibilityIdentifier("appVersion")
            }
            .tint(Gush.accent)
        }
        .scrollContentBackground(.hidden)
        .background(OnboardingPaper.color.ignoresSafeArea())
        .navigationTitle("profile")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: nudges)
        .sensoryFeedback(.selection, trigger: theme)
        .sheet(isPresented: $editingName) {
            YourName(saveTitle: "save name", onCancel: { editingName = false }) { editingName = false }
                .background(OnboardingPaper.color.ignoresSafeArea())
        }
    }

    /** "version 0.2 (2)": the version people see on TestFlight, then its build number */
    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "version \(short) (\(build))"
    }

    private func themeOption(_ option: HomeSurface) -> some View {
        let selected = theme == option
        return Button {
            withAnimation(.smooth(duration: 0.3)) { theme = option }
        } label: {
            VStack(spacing: 8) {
                HomeSurfaceBackground(surface: option)
                    .frame(width: 46, height: 46)
                    .clipShape(.circle)
                    .overlay { Circle().strokeBorder(Gush.ink.opacity(0.2), lineWidth: 1) }
                    .padding(4)
                    .overlay { Circle().strokeBorder(Gush.accent, lineWidth: 2.5).opacity(selected ? 1 : 0) }
                Text(option.title.lowercased())
                    .font(.footnote.weight(selected ? .semibold : .regular))
                    .foregroundStyle(selected ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(option.title) theme")
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("theme-\(option.rawValue)")
    }

    private var header: some View {
        VStack(spacing: 10) {
            if let name = store.profileName {
                StickerView(kind: .candy(name.lowercased()), width: 230)
                    .id(name)
                    .frame(height: 120)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(name)
                    .accessibilityIdentifier("savedProfileName")
            }
            Button(store.profileName == nil ? "add your name" : "edit name") { editingName = true }
                .buttonStyle(.borderless)
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    /** A day from today, the way people write it ("dec 3"). */
    static func date(_ days: Int) -> String {
        let d = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
        return "\(d.formatted(.dateTime.month(.abbreviated)).lowercased()) \(Calendar.current.component(.day, from: d))"
    }
}
