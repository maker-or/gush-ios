import Observation
import SwiftUI

/**
 * The sticker and onboarding state for the visual exploration. The day's sheet, sticker book,
 * question and name live here. RecordingLibrary stores kept audio separately.
 */

/** One place on the day's sheet. */
struct DaySlot: Identifiable {
    enum State: Equatable {
        /** earned and opened: the real sticker */
        case open(at: String)
        /** opened 2 hours after talking: tap to open */
        case ready
        /** talked, being made: opens at `readyAt` */
        case sealed(readyAt: String, fill: Double)
        /** not talked yet: a blank for a moment of the day */
        case empty
    }

    let id: Int
    /** the sticker it is (or will be, for the shape of its blank) */
    var kind: StickerKind
    /** the moment of the day it's for ("morning", "lunch") */
    var moment: String
    var state: State
    /** what was said, for the sticker's back */
    var said: String = ""
}

/** A day in the sticker book. */
struct BookDay: Identifiable {
    let id: String
    let title: String
    let stickers: [BookSticker]
}

struct BookSticker: Identifiable {
    let id = UUID()
    let kind: StickerKind
    let time: String
    let said: String
}

/** A milestone: celebrated once, kept forever, never lost. */
struct Milestone: Identifiable {
    let id: String
    let title: String
    let detail: String
    let sticker: StickerKind
    var earned: Bool
}

@Observable
final class GushStore {
    var name = "Maya"
    /** picked in the welcome; nil until then */
    var birthday: Date?
    var slots: [DaySlot]
    /** the day's question above "hold to talk": general at first, personal once there's a recording */
    var question = "how's your day going?"
    var book: [BookDay]
    var milestones: [Milestone]
    /** every moment ever kept: only ever goes up */
    var moments = 37

    @ObservationIgnored @AppStorage("onboarded") var onboarded = false

    init(firstDay: Bool = false) {
        slots = firstDay ? Self.firstDaySlots : Self.midDaySlots
        book = Self.sampleBook
        milestones = Self.sampleMilestones
        if firstDay {
            moments = 1
            book = []
        }
    }

    static let today: String = {
        let now = Date.now
        return "\(now.formatted(.dateTime.month(.abbreviated)).lowercased()) \(Calendar.current.component(.day, from: now))"
    }()

    /** Mid-afternoon on a normal day: two opened, one ready, one being made, two still to talk. */
    static let midDaySlots: [DaySlot] = [
        DaySlot(id: 0, kind: .candy("car cry", .grape), moment: "morning", state: .open(at: "8:40 am"),
                said: "cried in the car before work. the good kind, that song came on and it just happened."),
        DaySlot(id: 2, kind: .gummy("so much sun"), moment: "commute", state: .empty),
        DaySlot(id: 3, kind: .chrome(block: "lunch", script: "with sam"), moment: "lunch", state: .ready,
                said: "lunch with sam. she said yes to the trip!!"),
        DaySlot(id: 4, kind: .glass("calm"), moment: "evening", state: .empty),
        DaySlot(id: 5, kind: .vinyl("GYM"), moment: "after work", state: .sealed(readyAt: "4:12 pm", fill: 0.23),
                said: "first time back at the gym in weeks. legs are jelly."),
        DaySlot(id: 6, kind: .vinyl("NO"), moment: "night", state: .empty),
        DaySlot(id: 7, kind: .candy(today, .cherry), moment: "today", state: .empty),
        DaySlot(id: 8, kind: .glass("bedtime"), moment: "before bed", state: .empty),
    ]

    /** The very first day: only today's date, earned just by opening the app; the rest to talk for. */
    static let firstDaySlots: [DaySlot] = midDaySlots.map { slot in
        var s = slot
        s.state = slot.id == 7 ? .open(at: "for showing up") : .empty
        s.said = ""
        return s
    }

    static let sampleBook: [BookDay] = [
        BookDay(id: "today", title: "today", stickers: [
            BookSticker(kind: .candy(today, .cherry), time: "for showing up", said: "the day you're telling."),
            BookSticker(kind: .candy("car cry", .grape), time: "8:40 am", said: "cried in the car before work. the good kind, that song came on and it just happened."),
            BookSticker(kind: .gummy("so much sun"), time: "9:15 am", said: "walked the long way. it was so sunny i forgot my headphones were off."),
        ]),
        BookDay(id: "yesterday", title: "yesterday", stickers: [
            BookSticker(kind: .glass("16"), time: "7:02 am", said: "sixteen days in the new flat. it finally smells like us."),
            BookSticker(kind: .vinyl("NO"), time: "1:30 pm", said: "said no to the extra project. felt scary, then great."),
            BookSticker(kind: .chrome(block: "cafe", script: "with dad"), time: "4:45 pm", said: "dad tried oat milk. he will not be trying it again."),
            BookSticker(kind: .candy("late pasta", .grape), time: "10:20 pm", said: "pasta at 10pm because why not."),
        ]),
        BookDay(id: "mon", title: "mon · nov 24", stickers: [
            BookSticker(kind: .gummy("best day ever"), time: "6:10 pm", said: "got the call. i got it. best day ever, no notes."),
            BookSticker(kind: .vinyl("GUSH"), time: "8:00 pm", said: "told everyone. couldn't stop talking."),
            BookSticker(kind: .glass("WAITLIST"), time: "9:30 pm", said: "joined the pottery waitlist. future me will thank me."),
        ]),
    ]

    static let sampleMilestones: [Milestone] = [
        Milestone(id: "first", title: "first sticker", detail: "you said it out loud", sticker: .candy("first", .blueRaspberry), earned: true),
        Milestone(id: "full", title: "a full sheet", detail: "every moment of a day", sticker: .gummy("full day"), earned: true),
        Milestone(id: "week", title: "a week of you", detail: "seven days on one cover", sticker: .chrome(block: "week", script: "one"), earned: false),
        Milestone(id: "fifty", title: "50 moments", detail: "13 to go", sticker: .vinyl("50"), earned: false),
    ]

    // MARK: - what the screens do (all pretend)

    /** After talking: the next empty blank becomes a sticker being made, and the question turns personal. */
    func keep(_ kind: StickerKind, said: String, followUp: String) {
        moments += 1
        question = followUp
        guard let i = slots.firstIndex(where: { $0.state == .empty && $0.id != 7 }) else { return }
        slots[i].kind = kind
        slots[i].said = said
        slots[i].state = .sealed(readyAt: Self.inTwoHours, fill: 0.04)
    }

    func open(_ id: Int) {
        guard let i = slots.firstIndex(where: { $0.id == id }) else { return }
        slots[i].state = .open(at: "just now")
    }

    static var inTwoHours: String {
        Date.now.addingTimeInterval(2 * 60 * 60).formatted(date: .omitted, time: .shortened).lowercased()
    }
}
