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
            id: "car-cry", title: "Crying in the car (the good kind)",
            transcript: "okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly."),
        Scenario(
            id: "got-the-job", title: "Got the job",
            transcript: "I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum."),
        Scenario(
            id: "lunch-sam", title: "Lunch with Sam",
            transcript: "had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it."),
        Scenario(
            id: "gym-back", title: "Back at the gym",
            transcript: "first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever."),
        Scenario(
            id: "said-no", title: "Said no to the extra project",
            transcript: "so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after."),
        Scenario(
            id: "quiet-morning", title: "A quiet morning",
            transcript: "nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that."),
        Scenario(
            id: "rainy-commute", title: "Rainy commute, bad mood",
            transcript: "ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m."),
        Scenario(
            id: "dog-park", title: "The dog at the park",
            transcript: "there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon."),
        Scenario(
            id: "dad-cafe", title: "Coffee with dad",
            transcript: "took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home."),
        Scenario(
            id: "late-pasta", title: "Pasta at 10pm",
            transcript: "made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect."),
        Scenario(
            id: "grandma-recipe", title: "Grandma's recipe (bittersweet)",
            transcript: "i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen."),
        Scenario(
            id: "exam-nerves", title: "Exam tomorrow",
            transcript: "exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine."),
        Scenario(
            id: "sunset-walk", title: "Sunset walk",
            transcript: "went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it."),
        Scenario(
            id: "sixteen-days", title: "Sixteen days in the new flat",
            transcript: "sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now."),
        Scenario(
            id: "ramble", title: "Rambling, lots going on",
            transcript: "okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day."),
    ]
}
