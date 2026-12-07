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
        /** said, but not ready to open until `until` (two hours after talking); kept off the pile */
        case waiting(until: Date)
    }

    var isOpen: Bool { if case .open = state { true } else { false } }
    var until: Date? { if case let .waiting(until) = state { until } else { nil } }

    let id: Int
    var kind: StickerKind
    /** the moment of the day it's for ("morning", "lunch") */
    var moment: String
    var state: State
    /** what was said, for the sticker's back */
    var said: String = ""
}

/** Where a sticker was stuck down on home by hand as it was opened. */
struct Placed {
    /** its middle, on screen (global) */
    var center: CGPoint
    var width: CGFloat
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
    /** the sticker being opened right now: off the countdown and the pile until it's stuck down */
    var opening: Int?
    /** stickers stuck down by hand as they were opened, where they were put */
    var placed: [Int: Placed] = [:]

    @ObservationIgnored @AppStorage("onboarded") var onboarded = false

    /** how long a sticker takes to be ready after talking */
    static let wait: TimeInterval = 2 * 60 * 60

    /**
     * `waitingFor`: seconds until a sample sticker is ready, to look at the wait (`-screen waiting`,
     * `ready`, `ticking`). Negative means it's already ready.
     */
    init(firstDay: Bool = false, showcase: Bool = false, waitingFor: [TimeInterval] = []) {
        slots = showcase ? Self.showcaseSlots : firstDay ? Self.firstDaySlots : Self.midDaySlots
        milestones = Self.sampleMilestones
        for (i, seconds) in waitingFor.enumerated() {
            slots.append(DaySlot(id: 100 + i, kind: Self.waitingSamples[i % Self.waitingSamples.count], moment: "today",
                                 state: .waiting(until: .now + seconds), said: "the sun finally came out on the walk home."))
        }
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

    private static let waitingSamples: [StickerKind] = [.candy("sun's out"), .label("walk|home"), .badge("big day")]

    /** The very first morning: no stickers yet. */
    static let firstDaySlots: [DaySlot] = []

    static let sampleMilestones: [Milestone] = [
        Milestone(id: "first", title: "first sticker", detail: "you said it out loud", sticker: .candy("first"), earned: true),
        Milestone(id: "full", title: "a full sheet", detail: "every moment of a day", sticker: .label("full|day"), earned: true),
        Milestone(id: "week", title: "a week of you", detail: "seven days on one cover", sticker: .chrome(block: "week", script: "one"), earned: false),
        Milestone(id: "fifty", title: "50 moments", detail: "13 to go", sticker: .diecut("50 ♥"), earned: false),
    ]

    // MARK: - what the screens do (all pretend)

    /** After talking: the new sticker waits, face down, until it's ready two hours later. */
    func keep(_ kind: StickerKind, said: String, followUp: String) {
        moments += 1
        question = followUp
        let nextID = (slots.map(\.id).max() ?? -1) + 1
        let until = Date.now + Self.wait
        slots.append(DaySlot(id: nextID, kind: kind, moment: "today", state: .waiting(until: until), said: said))
        ReadyNotice.schedule(id: nextID, at: until)
    }

    /** Waiting stickers, soonest first (not the one being opened). */
    var waiting: [DaySlot] {
        slots.filter { $0.until != nil && $0.id != opening }.sorted { $0.until! < $1.until! }
    }

    /** Opened and stuck down on home by hand, right where it was let go. */
    func stick(_ id: Int, at center: CGPoint, width: CGFloat) {
        placed[id] = Placed(center: center, width: width)
        open(id)
        opening = nil
    }

    /** Opened: it joins the pile, stamped with when it was said rather than when it was opened. */
    func open(_ id: Int) {
        guard let i = slots.firstIndex(where: { $0.id == id }) else { return }
        let said = slots[i].until.map { ($0 - Self.wait).formatted(date: .omitted, time: .shortened).lowercased() } ?? "just now"
        slots[i].state = .open(at: said)
        ReadyNotice.cancel(id: id)
    }
}
