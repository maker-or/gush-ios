import SwiftUI

/// A single source of truth for the lazy grid, drag targets and the peeled sticker's landing size.
nonisolated struct StickerGridLayout: Equatable {
    static let padding: CGFloat = 16
    static let topMargin: CGFloat = 20
    static let bottomMargin: CGFloat = 12
    static let spacing: CGFloat = 8
    static let fill: CGFloat = 0.86

    /** a cell's width */
    let cell: CGFloat
    /** Leave room for the full height of a square or portrait sticker. */
    var row: CGFloat { (cell * Self.fill).rounded(.up) }

    init(width: CGFloat, height: CGFloat = .infinity) {
        // Keep the next row within reach on shorter screens and limit the
        // size of a single sticker on a wide sheet.
        let available = max(0, height - Self.topMargin - Self.bottomMargin)
        cell = max(0, min(width - 2 * Self.padding, 320, available * 0.6 / Self.fill))
    }

    static func stickerWidth(cell: CGFloat, aspect: CGFloat) -> CGFloat {
        cell * fill * min(1, aspect)
    }

    private var rowPitch: CGFloat { row + Self.spacing }

    /// Leave the final row fully visible even when the sheet has room for just one row.
    func topFade(distance: CGFloat, height: CGFloat) -> CGFloat {
        let room = height - row - StickerGridLayout.bottomMargin
        let fade = StickerGridLayout.topMargin + (distance * 1.75).rounded(.down)
        return min(96, max(0, room.rounded(.down)), fade)
    }

    func center(of index: Int) -> CGPoint {
        CGPoint(x: cell / 2, y: CGFloat(index) * rowPitch + row / 2)
    }

    /// Remember the row in the clear part of the sheet when a scroll ends.
    /// At the top, leave the sheet anchored to the first row in every layout.
    func focusIndex(distance: CGFloat, height: CGFloat, count: Int) -> Int? {
        guard distance > 1, count > 0 else { return nil }
        let midpoint = (topFade(distance: distance, height: height) + height - Self.bottomMargin) / 2
        let line = max(0, Int((distance + midpoint - Self.topMargin + Self.spacing / 2) / rowPitch))
        return min(count - 1, line)
    }

    func offset(centering index: Int, height: CGFloat) -> CGFloat {
        let center = Self.topMargin + center(of: index).y
        let fade = topFade(distance: center, height: height)
        return max(0, center - (fade + height - Self.bottomMargin) / 2)
    }

    func index(at point: CGPoint, visibleTop: CGFloat, count: Int) -> Int {
        // The entire landing cell must clear the same fade as the lifted sticker.
        let line = max(Int(ceil(visibleTop / rowPitch)), Int((point.y + Self.spacing / 2) / rowPitch))
        return min(max(0, line), max(0, count - 1))
    }
}

/// Home: the day's status at the top, the stickers under it, and the tab bar and mic at
/// the bottom. On one screen they stack; on a book (or a tabletop fold) the status gets the
/// first page and the stickers the second.
struct HomeLayout {
    /** the streak and chest row */
    static let statusHeight: CGFloat = 56
    /** the tabs and the mic, at the foot of the sticker page */
    static let barHeight: CGFloat = 88

    let ticket: CGRect
    let sheet: CGRect
    let sideBySide: Bool

    init(size: CGSize, panes: JournalPanes?) {
        sideBySide = panes?.axis == .horizontal
        if let panes {
            ticket = panes.first
            sheet = panes.second
        } else {
            let height = Self.statusHeight
            ticket = CGRect(x: 0, y: 0, width: size.width, height: height)
            sheet = CGRect(x: 0, y: height, width: size.width, height: max(0, size.height - height))
        }
    }
}
