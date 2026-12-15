import SwiftUI

/// A few loud, playful lines over the stickers: how much of today's promise is kept, in big
/// words. The emoji crowded between them are kept in each note but hidden (`showsEmoji`), so the
/// words carry the message alone; VoiceOver reads only them.
struct DayNote: View {
    let kept: Int
    let goal: Int

    private static let size: CGFloat = 40
    /** off for now: words only, same styles. Flip back on to crowd the emoji in again. */
    private static let showsEmoji = false
    /** most words: quiet, but dark enough for 3:1 on white at this size */
    private static let soft = Color(white: 0.56)
    /** the words the day hangs on */
    private static let strong = Color.black
    private static let coral = Color(red: 1, green: 0.4, blue: 0.3)
    private static let sky = Color(red: 0.13, green: 0.55, blue: 1)
    private static let violet = Color(red: 0.56, green: 0.34, blue: 0.98)
    private static let pink = Color(red: 1, green: 0.27, blue: 0.6)
    private static let green = Color(red: 0.07, green: 0.7, blue: 0.38)
    private static let numbers = ["zero", "one", "two", "three", "four", "five"]

    private enum Piece {
        case soft(String)
        case strong(String)
        case pop(String, Color)
        case emoji(String)
    }

    private func word(_ n: Int) -> String { n < Self.numbers.count ? Self.numbers[n] : "\(n)" }

    /** the pieces on screen, and the plain sentence for VoiceOver */
    private var note: ([Piece], String) {
        let left = max(0, goal - kept)
        if kept == 0 {
            return ([.soft("Fresh"), .emoji("🌅🥐"), .strong("day!"), .emoji("☕️"), .pop(word(goal), Self.coral),
                     .emoji("🫧🎈"), .soft("little moments"), .emoji("🐶🎧"), .soft("to"), .pop("keeeep", Self.violet), .emoji("🌼")],
                    "Fresh day! \(word(goal)) little moments to keep.")
        }
        if left == 0 && kept == goal {
            return ([.soft("All"), .pop(word(goal), Self.green), .emoji("🥳"), .soft("kept!"), .emoji("🎉🎊"),
                     .strong("today's safe"), .emoji("🔒"), .soft("and your flame is"), .pop("liiit", Self.coral), .emoji("🔥🔥")],
                    "All \(word(goal)) kept! Today's safe and your flame is lit.")
        }
        if left == 0 {
            return ([.pop("Bonus", Self.pink), .emoji("🍩🍓"), .soft("one!"), .strong("today's"), .soft("getting"),
                     .emoji("🌈"), .pop("gooood", Self.sky), .emoji("✨💃")],
                    "Bonus one! Today's getting good.")
        }
        if left == 1 {
            return ([.pop(word(kept).capitalized, Self.violet), .emoji("✌️😎"), .soft("down, just"),
                     .pop("one mooore", Self.pink), .emoji("🍩"), .soft("before"), .strong("bedtime"), .emoji("🌙🛌")],
                    "\(word(kept).capitalized) down, just one more before bedtime.")
        }
        return ([.pop(word(kept).capitalized, Self.coral), .emoji("🧃"), .soft("down!"), .emoji("🎉✨"),
                 .pop("\(word(left)) more", Self.sky), .emoji("🌙"), .soft("before"), .strong("today"),
                 .soft("runs offff"), .emoji("🏃‍♀️💨")],
                "\(word(kept).capitalized) down! \(word(left)) more before today runs off.")
    }

    private static func unbroken(_ words: String) -> String {
        words.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    private func text(_ pieces: [Piece]) -> Text {
        let shown = Self.showsEmoji ? pieces : pieces.filter { if case .emoji = $0 { false } else { true } }
        return shown.enumerated().reduce(Text("")) { line, item in
            let (index, piece) = item
            let gap = Text(index == 0 ? "" : " ")
            let next: Text = switch piece {
            case .soft(let words): Text(words).foregroundStyle(Self.soft)
            // a highlighted phrase never breaks across lines
            case .strong(let words): Text(Self.unbroken(words)).foregroundStyle(Self.strong)
            case .pop(let words, let color): Text(Self.unbroken(words)).foregroundStyle(color)
            // a touch bigger than the letters, sitting on the same middle
            case .emoji(let emoji): Text(emoji).font(.system(size: Self.size * 1.12)).baselineOffset(-Self.size * 0.06)
            }
            return Text("\(line)\(gap)\(next)")
        }
    }

    var body: some View {
        let (pieces, spoken) = note
        text(pieces)
            .font(.system(size: Self.size, weight: .bold).width(.expanded))
            .tracking(-1.2)
            .multilineTextAlignment(.leading)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 36)
            .padding(.bottom, 28)
            .contentTransition(.opacity)
            .animation(.smooth, value: kept)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
            .accessibilityIdentifier("dayNote")
    }
}

#Preview {
    ScrollView {
        ForEach(0...4, id: \.self) { DayNote(kept: $0, goal: 3) }
    }
}
