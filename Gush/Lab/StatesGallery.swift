import SwiftUI

/**
 * Every screen and state in one list, for looking around the exploration: tap one and it opens
 * there. Includes the ones that are hard to reach by using the app (the microphone off, an empty
 * sticker book, the first day, each welcome step).
 */
struct StatesGallery: View {
    let onPick: (String) -> Void
    let onClose: () -> Void

    private let sections: [(String, [(String, String, String)])] = [
        ("the day", [
            ("home, mid-afternoon", "rectangle.stack.fill", "home"),
            ("talking", "mic.fill", "talk"),
            ("keeping it (after talking)", "hand.draw.fill", "keep"),
            ("opening a sticker", "sparkles", "reveal"),
        ]),
        ("your stickers", [
            ("sticker book", "star.square.on.square.fill", "book"),
            ("previously", "clock.arrow.circlepath", "previously"),
            ("one sticker", "rectangle.portrait.fill", "detail"),
            ("profile", "person.crop.circle.fill", "profile"),
        ]),
        ("when things aren't there yet", [
            ("microphone off", "mic.slash.fill", "micoff"),
            ("first day: nothing kept yet", "sun.max.fill", "relaunch:firstday"),
            ("empty sticker book", "tray.fill", "relaunch:emptybook"),
        ]),
        ("the welcome", OnboardingFlow.Step.allCases.map { step in
            (Self.title(step), "\(step.rawValue + 1).circle.fill", "\(step)")
        }),
    ]

    var body: some View {
        NavigationStack {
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
            .scrollContentBackground(.hidden)
            .background(Gush.page.ignoresSafeArea())
            .navigationTitle("every screen")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done", action: onClose)
                }
            }
        }
        .tint(Gush.orange)
    }

    private static func title(_ step: OnboardingFlow.Step) -> String {
        switch step {
        case .name: "the name"
        case .promise: "five words"
        case .hello: "nice to meet you"
        case .intro: "what gush does"
        case .nudges: "check-in routine"
        case .moment: "their first moment"
        case .gift: "the gift"
        case .surface: "where stickers live"
        case .yourName: "your name"
        case .birthday: "birthday"
        case .icon: "app icon"
        case .paywall: "the plans"
        case .done: "you're in"
        }
    }
}
