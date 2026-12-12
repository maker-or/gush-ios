import Foundation

/**
 * Voice notes, as the transcription would come back: unpunctuated in places, with the ums and
 * restarts people actually say.
 */
public struct Scenario: Codable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let transcript: String
}

public enum Scenarios {
    public static let all: [Scenario] = [
        Scenario(
            id: "lunch-sam", title: "Lunch with Sam",
            transcript: "had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it."),
        Scenario(
            id: "gym-back", title: "Back at the gym",
            transcript: "first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever."),
        Scenario(
            id: "dad-cafe", title: "Coffee with dad",
            transcript: "took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home."),
        Scenario(
            id: "grandma-recipe", title: "Grandma's recipe (bittersweet)",
            transcript: "i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen."),
        Scenario(
            id: "exam-nerves", title: "Exam tomorrow",
            transcript: "exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine."),
    ]
}
