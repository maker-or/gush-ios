import SwiftUI

/**
 * Your profile: your name on a crayon sticker, then the settings that matter: the app icon, which moments you get a nudge for, personal nudges
 * (written on your phone, never sent anywhere), keeping private things off the lock screen, and
 * your free week with its exact dates. The nudge and plan sections are still prototypes.
 */
struct ProfileScreen: View {
    @Environment(GushStore.self) private var store
    var onReplayOnboarding: () -> Void = {}

    @State private var nudges: Set<String> = ["morning", "lunch", "evening"]
    @State private var personal = true
    @State private var lockScreen = true
    @State private var editingName = false
    @State private var greatSpins = 0
    /** read again on the way back from choosing one */
    @State private var appIcon = AppIconStyle.current

    private let moments = ["morning", "commute", "lunch", "after work", "evening", "before bed"]

    var body: some View {
        JournalPages {
            List {
                identity
                previewOptions
            }
        } secondary: {
            List { preferences }
        } compact: {
            List {
                identity
                preferences
                previewOptions
            }
        }
        .scrollContentBackground(.hidden)
        .background(OnboardingPaper.color.ignoresSafeArea())
        .navigationTitle("profile")
        .navigationBarTitleDisplayMode(.inline)
        .overlay { Confetti(trigger: greatSpins, origin: UnitPoint(x: 0.5, y: 0.22)) }
        .sensoryFeedback(.selection, trigger: nudges)
        .onAppear { appIcon = .current }
        .sheet(isPresented: $editingName) {
            YourName(saveTitle: "save name", onCancel: { editingName = false }) { editingName = false }
                .background(OnboardingPaper.color.ignoresSafeArea())
        }
    }

    @ViewBuilder private var identity: some View {
        Section {
            header
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
        }

        Section {
            NavigationLink(value: RootView.Route.appIcon) {
                LabeledContent("app icon") {
                    GushIcon(style: appIcon, size: 32)
                }
            }
            .accessibilityIdentifier("appIconRow")
            NavigationLink(value: RootView.Route.performance) {
                LabeledContent("performance report") {
                    Image(systemName: "waveform.path.ecg").foregroundStyle(Gush.accent)
                }
            }
            .accessibilityIdentifier("performanceReportRow")
            #if DEBUG
            NavigationLink(value: RootView.Route.boltLab) {
                LabeledContent("bolt lab (debug)") {
                    Image(systemName: "bolt.circle").foregroundStyle(Gush.accent)
                }
            }
            #endif
        }
    }

    @ViewBuilder private var preferences: some View {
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
    }

    private var previewOptions: some View {
        @Bindable var store = store
        return Section {
            Toggle("Show test stickers", isOn: $store.showTestData)
                .accessibilityIdentifier("showTestStickers")
            Button("watch the welcome again", action: onReplayOnboarding)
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

    /** "version 0.2 (2)": the version people see on TestFlight, then its build number */
    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "version \(short) (\(build))"
    }

    private var header: some View {
        VStack(spacing: 10) {
            if let name = store.profileName {
                let kind = StickerKind.crayon(name.lowercased())
                StickerView(kind: kind, width: min(230, 120 * StickerArt.shared.aspect(kind)))
                    .id(name)
                    .frame(height: 120)
                    .modifier(Spinnable { greatSpins += 1 })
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
