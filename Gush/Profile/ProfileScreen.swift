import SwiftUI

/**
 * Your profile: your name on a candy sticker, then the settings that matter: which moments you get a nudge for, personal nudges
 * (written on your phone, never sent anywhere), keeping private things off the lock screen, and
 * your free week with its exact dates. Nothing here is wired up.
 */
struct ProfileScreen: View {
    @Environment(GushStore.self) private var store
    var onReplayOnboarding: () -> Void = {}
    var onStates: () -> Void = {}

    @State private var nudges: Set<String> = ["morning", "lunch", "evening"]
    @State private var personal = true
    @State private var lockScreen = true

    private let moments = ["morning", "commute", "lunch", "after work", "evening", "before bed"]

    var body: some View {
        List {
            Section {
                header
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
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
                Button("watch the welcome again", action: onReplayOnboarding)
                Button("every screen and state", action: onStates)
            } header: {
                Text("for looking around")
            }
            .tint(Gush.orange)
        }
        .scrollContentBackground(.hidden)
        .background(OnboardingPaper.color.ignoresSafeArea())
        .navigationTitle("profile")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: nudges)
    }

    private var header: some View {
        VStack(spacing: 6) {
            StickerView(kind: .candy(store.name.lowercased()), width: 230)
                .frame(height: 120)
                .accessibilityLabel(store.name)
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
