import SwiftUI

/// A single source of truth for the lazy grid, drag targets and the peeled sticker's landing size.
nonisolated struct StickerGridLayout: Equatable {
    static let padding: CGFloat = 16
    static let topMargin: CGFloat = 20
    static let bottomMargin: CGFloat = 12
    static let spacing: CGFloat = 8
    static let fill: CGFloat = 0.86
    /** Rows are shorter than they're wide: most stickers are wider than tall, so the rows sit close. */
    static let rowAspect: CGFloat = 0.72

    let columns: Int
    /** a cell's width */
    let cell: CGFloat
    /** a row's height */
    var row: CGFloat { (cell * Self.rowAspect).rounded() }

    init(width: CGFloat) {
        // Keep pairs together. Add a second pair once each cell can hold the artwork at 130pt.
        columns = width >= 4 * 130 + 2 * Self.padding + 3 * Self.spacing ? 4 : 2
        let gutters = 2 * Self.padding + CGFloat(columns - 1) * Self.spacing
        cell = max(0, (width - gutters) / CGFloat(columns))
    }

    static func stickerWidth(cell: CGFloat, aspect: CGFloat) -> CGFloat {
        cell * fill * min(1, aspect)
    }

    private var pitch: CGFloat { cell + Self.spacing }
    private var rowPitch: CGFloat { row + Self.spacing }

    /// Leave the final row fully visible even when the sheet has room for just one row.
    func topFade(distance: CGFloat, height: CGFloat) -> CGFloat {
        let room = height - row - StickerGridLayout.bottomMargin
        let fade = StickerGridLayout.topMargin + (distance * 1.75).rounded(.down)
        return min(96, max(0, room.rounded(.down)), fade)
    }

    func center(of index: Int) -> CGPoint {
        CGPoint(x: CGFloat(index % columns) * pitch + cell / 2,
                y: CGFloat(index / columns) * rowPitch + row / 2)
    }

    /// Remember the row in the clear part of the sheet when a scroll ends.
    /// At the top, leave the sheet anchored to the first row in every layout.
    func focusIndex(distance: CGFloat, height: CGFloat, count: Int) -> Int? {
        guard distance > 1, count > 0 else { return nil }
        let midpoint = (topFade(distance: distance, height: height) + height - Self.bottomMargin) / 2
        let line = max(0, Int((distance + midpoint - Self.topMargin + Self.spacing / 2) / rowPitch))
        return min(count - 1, line * columns)
    }

    func offset(centering index: Int, height: CGFloat) -> CGFloat {
        let center = Self.topMargin + center(of: index).y
        let fade = topFade(distance: center, height: height)
        return max(0, center - (fade + height - Self.bottomMargin) / 2)
    }

    func index(at point: CGPoint, visibleTop: CGFloat, count: Int) -> Int {
        let column = min(columns - 1, max(0, Int((point.x + Self.spacing / 2) / pitch)))
        // The entire landing cell must clear the same fade as the lifted sticker.
        let line = max(Int(ceil(visibleTop / rowPitch)), Int(point.y / rowPitch))
        return min(max(0, line * columns + column), max(0, count - 1))
    }
}

/// Home: the day's status and pebbles at the top, the stickers under them, and the tab bar and mic at
/// the bottom. On one screen they stack; on a book (or a tabletop fold) the status and pebbles get the
/// first page and the stickers the second.
struct HomeLayout {
    /** the streak and countdown row */
    static let statusHeight: CGFloat = 56
    /** the tabs and the mic, at the foot of the sticker page */
    static let barHeight: CGFloat = 88

    let ticket: CGRect
    let sheet: CGRect
    let grid: StickerGridLayout
    let sideBySide: Bool

    /** `pebbles` false leaves out the cluster's room, so the stickers start right under the status row */
    init(size: CGSize, panes: JournalPanes?, goal: Int, pebbles: Bool = true) {
        sideBySide = panes?.axis == .horizontal
        grid = StickerGridLayout(width: panes?.second.width ?? size.width)
        if let panes {
            ticket = panes.first
            sheet = panes.second
        } else {
            // The pebbles' room is kept for the bonus pebble too, so earning it doesn't move the stickers.
            let top = Self.statusHeight + (pebbles ? DayPebbles.height(goal: goal) + 16 : 0)
            // Always leave a whole row of stickers above the bar.
            let firstRow = StickerGridLayout.topMargin + grid.row + StickerGridLayout.bottomMargin
            let height = min(top, max(Self.statusHeight, size.height - Self.barHeight - firstRow))
            ticket = CGRect(x: 0, y: 0, width: size.width, height: height)
            sheet = CGRect(x: 0, y: height, width: size.width, height: max(0, size.height - height))
        }
    }
}
