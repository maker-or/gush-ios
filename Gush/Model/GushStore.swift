import Observation
import SwiftUI

/**
 * The sticker and onboarding state for the visual exploration. The day's sheet, milestones,
 * question and name live here. RecordingLibrary stores kept audio separately.
 */

/** One sticker on the day's sheet. */
struct DaySlot: Identifiable {
    enum State: Equatable {
        /** earned and opened: the real sticker */
        case open(at: String)
    }

    let id: Int
    var kind: StickerKind
    /** the moment of the day it's for ("morning", "lunch") */
    var moment: String
    var state: State
    /** what was said, for the sticker's back */
    var said: String = ""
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
    var milestones: [Milestone]
    /** every moment ever kept: only ever goes up */
    var moments = 37

    @ObservationIgnored @AppStorage("onboarded") var onboarded = false

    init(firstDay: Bool = false, showcase: Bool = false) {
        slots = showcase ? Self.showcaseSlots : firstDay ? Self.firstDaySlots : Self.midDaySlots
        milestones = Self.sampleMilestones
        if !firstDay {
            question = "how are the jelly legs holding up?"
        }
        if firstDay {
            moments = 1
        }
    }

    static let today: String = {
        let now = Date.now
        return "\(now.formatted(.dateTime.month(.abbreviated)).lowercased()) \(Calendar.current.component(.day, from: now))"
    }()

    /** Mid-afternoon on a day: a stack of today's opened stickers. */
    static let midDaySlots: [DaySlot] = [
        DaySlot(id: 0, kind: .label("car cry|again"), moment: "morning", state: .open(at: "8:40 am"),
                said: "cried in the car before work. the good kind, that song came on and it just happened."),
        DaySlot(id: 4, kind: .candy("iced matcha"), moment: "morning", state: .open(at: "9:50 am"),
                said: "walked out in the sun for an iced matcha and forgot my headphones."),
        DaySlot(id: 1, kind: .chrome(block: "lunch", script: "with sam"), moment: "lunch", state: .open(at: "12:40 pm"),
                said: "lunch with sam. she said yes to the trip!!"),
        DaySlot(id: 2, kind: .badge("so much"), moment: "after work", state: .open(at: "4:12 pm"),
                said: "finally wrapped up the deck before five."),
        DaySlot(id: 5, kind: .diecut("I ♥ GYM"), moment: "midday", state: .open(at: "12:15 pm"),
                said: "first time back at the gym in weeks. legs are jelly."),
        DaySlot(id: 6, kind: .pixel("oops!"), moment: "midday", state: .open(at: "1:05 pm"),
                said: "replied-all to the whole team thread instead of just sam."),
        DaySlot(id: 7, kind: .chrome(block: "sunny", script: "walk"), moment: "afternoon", state: .open(at: "2:20 pm"),
                said: "took the long way back through the park."),
    ]

    /** Every kind of sticker there is, opened on one sheet, to look at them together (-screen stickers). */
    static let showcaseSlots: [DaySlot] = {
        let kinds: [StickerKind] = [
            .candy("candy"), .chrome(block: "chrome", script: "foil"),
            .label("printed|label"), .diecut("I ♥ ME"),
            .pixel("oops!"), .disc("weird huh?"),
            .badge("so much"), .collage("forever|young"),
            .texts("lol i failed|lol me too"), .arcade("game|over"),
        ]
        return kinds.enumerated().map { i, kind in
            DaySlot(id: 10 + i, kind: kind, moment: "showcase", state: .open(at: ""))
        }
    }()

    /** The very first morning: no stickers yet. */
    static let firstDaySlots: [DaySlot] = []

    static let sampleMilestones: [Milestone] = [
        Milestone(id: "first", title: "first sticker", detail: "you said it out loud", sticker: .candy("first"), earned: true),
        Milestone(id: "full", title: "a full sheet", detail: "every moment of a day", sticker: .label("full|day"), earned: true),
        Milestone(id: "week", title: "a week of you", detail: "seven days on one cover", sticker: .chrome(block: "week", script: "one"), earned: false),
        Milestone(id: "fifty", title: "50 moments", detail: "13 to go", sticker: .diecut("50 ♥"), earned: false),
    ]

    // MARK: - what the screens do (all pretend)

    /** After talking: add the new sticker directly to the sheet and update the question. */
    func keep(_ kind: StickerKind, said: String, followUp: String) {
        moments += 1
        question = followUp
        let nextID = (slots.map(\.id).max() ?? -1) + 1
        slots.append(DaySlot(id: nextID, kind: kind, moment: "today", state: .open(at: "just now"), said: said))
    }

    func open(_ id: Int) {
        guard let i = slots.firstIndex(where: { $0.id == id }) else { return }
        slots[i].state = .open(at: "just now")
    }
}
