import Foundation

/**
 * What Gush asks above the rings. Each one is about something a person could actually answer, suits
 * the hour, and leaves room for a bad day as much as a good one. Never about stickers or recording.
 */
enum TalkQuestions {
    static let morning = [
        "what's already on your mind?",
        "what are you hoping happens today?",
        "how did you wake up feeling?",
        "what's the one thing today is about?",
        "what are you a little nervous about?",
    ]
    static let daytime = [
        "what surprised you today?",
        "what's been the best bit so far?",
        "what's been bugging you today?",
        "what would you text your best friend right now?",
        "who have you been thinking about?",
    ]
    static let evening = [
        "so, how did it really go?",
        "what do you want to remember about today?",
        "who made today better?",
        "what haven't you told anyone yet?",
        "what almost went wrong today?",
    ]
    static let night = [
        "what's keeping you up?",
        "what are you still thinking about?",
        "if today had a title, what would it be?",
        "what can you let go of tonight?",
        "what was the small good thing today?",
    ]

    /// `turn` counts up with every talk, so each question waits its turn and none repeats back to back.
    static func question(at date: Date, turn: Int, calendar: Calendar = .current) -> String {
        let questions = switch calendar.component(.hour, from: date) {
        case 4..<11: morning
        case 11..<17: daytime
        case 17..<22: evening
        default: night
        }
        return questions[turn % questions.count]
    }
}
