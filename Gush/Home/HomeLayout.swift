import SwiftUI

/// A single source of truth for the lazy grid, drag targets and the peeled sticker's landing size.
nonisolated struct StickerGridLayout: Equatable {
    static let padding: CGFloat = 16
    static let topMargin: CGFloat = 20
    static let bottomMargin: CGFloat = 12
    static let spacing: CGFloat = 8
    static let fill: CGFloat = 0.86

    let columns: Int
    let cell: CGFloat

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

    /// Leave the final row fully visible even when the sheet has room for just one row.
    func topFade(distance: CGFloat, height: CGFloat) -> CGFloat {
        let room = height - cell - StickerGridLayout.bottomMargin
        let fade = StickerGridLayout.topMargin + (distance * 1.75).rounded(.down)
        return min(96, max(0, room.rounded(.down)), fade)
    }

    func center(of index: Int) -> CGPoint {
        CGPoint(x: CGFloat(index % columns) * pitch + cell / 2,
                y: CGFloat(index / columns) * pitch + cell / 2)
    }

    /// Remember the row in the clear part of the sheet when a scroll ends.
    /// At the top, leave the sheet anchored to the first row in every layout.
    func focusIndex(distance: CGFloat, height: CGFloat, count: Int) -> Int? {
        guard distance > 1, count > 0 else { return nil }
        let midpoint = (topFade(distance: distance, height: height) + height - Self.bottomMargin) / 2
        let row = max(0, Int((distance + midpoint - Self.topMargin + Self.spacing / 2) / pitch))
        return min(count - 1, row * columns)
    }

    func offset(centering index: Int, height: CGFloat) -> CGFloat {
        let center = Self.topMargin + center(of: index).y
        let fade = topFade(distance: center, height: height)
        return max(0, center - (fade + height - Self.bottomMargin) / 2)
    }

    func index(at point: CGPoint, visibleTop: CGFloat, count: Int) -> Int {
        let column = min(columns - 1, max(0, Int((point.x + Self.spacing / 2) / pitch)))
        // The entire landing cell must clear the same fade as the lifted sticker.
        let row = max(Int(ceil(visibleTop / pitch)), Int(point.y / pitch))
        return min(max(0, row * columns + column), max(0, count - 1))
    }
}

/// In a book the ticket gets its full page. In a tall window it tucks behind the sheet.
struct HomeLayout {
    static let compactFooterHeight: CGFloat = 76
    static let sheetHeaderHeight: CGFloat = 56
    private static let sheetFooterHeight: CGFloat = 104

    let ticket: CGRect
    let sheet: CGRect
    let grid: StickerGridLayout
    let sideBySide: Bool

    /// Use the horizontal navigation bar for status when the sheet needs the whole page.
    let fitsSheetHeader: Bool

    func footerHeight(inlineStatus: Bool) -> CGFloat {
        if !sideBySide { return Self.compactFooterHeight }
        return inlineStatus ? Self.sheetFooterHeight : 96
    }

    /// With `floatingMic`, the mic floats over a sheet that runs to the bottom, so there's no
    /// footer, and the sheet rises toward the gems until three whole rows show.
    init(size: CGSize, panes: JournalPanes?, goal: Int, floatingMic: Bool = false) {
        sideBySide = panes?.axis == .horizontal
        grid = StickerGridLayout(width: panes?.second.width ?? size.width)
        let firstRow = StickerGridLayout.topMargin + grid.cell + StickerGridLayout.bottomMargin
        let rows: CGFloat = floatingMic ? 3 : 1
        let wantedRows = StickerGridLayout.topMargin + rows * grid.cell + (rows - 1) * StickerGridLayout.spacing
            + StickerGridLayout.bottomMargin
        let footer = floatingMic ? 0 : Self.compactFooterHeight
        if let panes {
            ticket = panes.first
            sheet = panes.second
        } else {
            let scale = min(324, max(0, size.width - 48)) / TicketTokens.width
            let gems = TicketGemLayout(goal: goal).bottom * scale
            let preferred = max(gems + 44, min(400, size.height * 0.46))
            // Borrow space from the soft edge under the gems to keep whole rows in view (one above
            // the footer's mic in Split View, three under a floating mic). The ticket artwork and
            // sticker sizes don't change, and the sheet never covers the gems.
            let ticketHeight = min(preferred, max(gems + 24, size.height - footer - wantedRows))
            ticket = CGRect(x: 0, y: 0, width: size.width, height: min(size.height, ticketHeight))
            sheet = CGRect(x: 0, y: ticket.maxY, width: size.width, height: max(0, size.height - ticket.height))
        }
        fitsSheetHeader = sheet.height >= Self.sheetHeaderHeight + firstRow + Self.sheetFooterHeight
    }
}
