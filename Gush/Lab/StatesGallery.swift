import SwiftUI

/**
 * Every screen and state in one list, for looking around the exploration: tap one and it opens
 * there. Includes the ones that are hard to reach by using the app (the microphone off, the first
 * day, each welcome step).
 */
struct StatesGallery: View {
    let onPick: (String) -> Void
    let onClose: () -> Void

    private let sections: [(String, [(String, String, String)])] = [
        ("the day", [
            ("home", "rectangle.stack.fill", "home"),
            ("talking", "mic.fill", "talk"),
            ("keeping it (after talking)", "hand.draw.fill", "keep"),
            ("opening a sticker", "sparkles", "reveal"),
            ("golden ticket", "ticket", "golden-ticket"),
        ]),
        ("you", [
            ("your life (pinch home together)", "square.grid.3x3.fill", "life"),
            ("profile", "person.crop.circle.fill", "profile"),
            ("app icon", "app.badge", "icon"),
            ("the plans sheet", "creditcard", "paywall"),
        ]),
        ("when things aren't there yet", [
            ("microphone off", "mic.slash.fill", "micoff"),
            ("first day: nothing kept yet", "sun.max.fill", "relaunch:firstday"),
        ]),
        ("the welcome", OnboardingFlow.Step.allCases.map { step in
            (Self.title(step), "\(step.rawValue + 1).circle.fill", "\(step)")
        }),
    ]

    var body: some View {
        NavigationStack {
            JournalPages {
                menu(sections.dropLast())
            } secondary: {
                menu(sections.suffix(1))
            } compact: {
                menu(sections[...])
            }
            .scrollContentBackground(.hidden)
            .background(Gush.page.ignoresSafeArea())
            .navigationTitle("every screen")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done", systemImage: "checkmark", action: onClose)
                }
            }
        }
        .tint(Gush.accent)
    }

    private func menu(_ sections: ArraySlice<(String, [(String, String, String)])>) -> some View {
        List {
            ForEach(sections, id: \.0) { section in
                Section(section.0) {
                    ForEach(section.1, id: \.2) { title, symbol, target in
                        if target.hasPrefix("relaunch:") {
                            LabeledContent {
                                Text("launch with -screen \(target.dropFirst(9))").font(.caption).foregroundStyle(.secondary)
                            } label: {
                                Label(title, systemImage: symbol)
                            }
                        } else {
                            Button { onPick(target) } label: {
                                Label(title, systemImage: symbol)
                            }
                            .tint(.primary)
                        }
                    }
                }
            }
        }
    }

    private static func title(_ step: OnboardingFlow.Step) -> String {
        switch step {
        case .name: "the name"
        case .promise: "five words"
        case .hello: "nice to meet you"
        case .intro: "what gush does"
        case .nudges: "check-in routine"
        case .committed: "daily commitment"
        case .moment: "their first moment"
        case .yourName: "your name"
        case .birthday: "birthday"
        case .done: "you're in"
        }
    }
}
