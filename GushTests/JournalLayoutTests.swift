import SwiftUI
import Testing
@testable import Gush

@MainActor
struct JournalLayoutTests {
    @Test func aNarrowWindowKeepsOnePageEvenOnARegularDisplay() {
        let size = CGSize(width: 382, height: 610)
        for regular in [true, false] {
            #expect(JournalPanes(size: size, regularWidth: regular, division: nil) == nil)
        }
        // A small intersection with a neighbouring app's divider isn't a second pane.
        let edge = CGRect(x: -18, y: 0, width: 22, height: 610)
        #expect(JournalPanes(size: size, regularWidth: false, division: edge) == nil)
        let sliver = CGRect(x: 358, y: 0, width: 20, height: 610)
        #expect(JournalPanes(size: size, regularWidth: true, division: sliver) == nil)
    }

    @Test func splitViewFitsTheTopSticker() {
        let size = CGSize(width: 385, height: 611)
        let layout = HomeLayout(size: size, panes: nil)
        let viewport = layout.sheet.height - HomeLayout.barHeight
        let grid = StickerGridLayout(width: layout.sheet.width, height: viewport)
        #expect(grid.cell <= layout.sheet.width - 2 * StickerGridLayout.padding)
        #expect(StickerGridLayout.topMargin + grid.center(of: 1).y < viewport - StickerGridLayout.bottomMargin)
        #expect(viewport >= StickerGridLayout.topMargin + grid.row + StickerGridLayout.bottomMargin)
        #expect(layout.status.height == HomeLayout.statusHeight)
    }

    @Test func aTinyWindowStillKeepsTheStatusAndARow() {
        let size = CGSize(width: 320, height: 420)
        let layout = HomeLayout(size: size, panes: nil)
        #expect(layout.status.height >= HomeLayout.statusHeight)
        let viewport = layout.sheet.height - HomeLayout.barHeight
        let grid = StickerGridLayout(width: layout.sheet.width, height: viewport)
        #expect(viewport >= StickerGridLayout.topMargin + grid.row + StickerGridLayout.bottomMargin)
    }

    @Test func sideToolbarsCanMoveTheFoldOffCenter() throws {
        let size = CGSize(width: 867, height: 611)
        for x in [372.0, 456.0] {
            let divider = CGRect(x: x, y: -20, width: 40, height: 680)
            let panes = try #require(JournalPanes(size: size, regularWidth: true, division: divider))
            let layout = HomeLayout(size: size, panes: panes)
            #expect(layout.sideBySide)
            #expect(layout.status.maxX == divider.minX)
            #expect(layout.sheet.minX == divider.maxX)
            #expect(layout.sheet.maxX == size.width)
            #expect(layout.sheet.width == size.width - divider.maxX)
        }
    }

    @Test func tabletopKeepsArtworkAboveAndOneColumnBelow() throws {
        let size = CGSize(width: 669, height: 835)
        let fold = CGRect(x: -10, y: 373, width: 690, height: 40)
        let panes = try #require(JournalPanes(size: size, regularWidth: true, division: fold))
        let layout = HomeLayout(size: size, panes: panes)
        #expect(!layout.sideBySide)
        #expect(layout.status.maxY == fold.minY)
        #expect(layout.sheet.minY == fold.maxY)
        #expect(layout.sheet.maxY == size.height)
        let grid = StickerGridLayout(width: layout.sheet.width, height: layout.sheet.height - HomeLayout.barHeight)
        #expect(grid.center(of: 1).x == grid.center(of: 0).x)
        #expect(grid.center(of: 1).y > grid.center(of: 0).y + grid.row)
    }

    @Test func aFlatFoldKeepsTheSplitAtTheHinge() throws {
        let size = CGSize(width: 669, height: 835)
        let flat = CGRect(x: -10, y: 393, width: 690, height: 0)
        let panes = try #require(JournalPanes(size: size, regularWidth: true, division: flat))
        #expect(panes.axis == .vertical)
        #expect(panes.first.maxY == flat.minY)
        #expect(panes.second.minY == flat.minY)
    }

    @Test func aFoldAtTheTopOfAWindowLeavesOnePage() {
        let size = CGSize(width: 669, height: 600)
        let graze = CGRect(x: -10, y: 6, width: 690, height: 40)
        #expect(JournalPanes(size: size, regularWidth: true, division: graze) == nil)
    }

    @Test func shortWindowsKeepBothPagesAvailable() throws {
        let size = CGSize(width: 594, height: 408)
        let panes = try #require(JournalPanes(size: size, regularWidth: false, division: nil))
        #expect(panes.axis == .horizontal)
        #expect(panes.first.width == size.width / 2)
        #expect(panes.second.maxX == size.width)
        #expect(panes.second.height == size.height)
    }

    @Test func shortLandscapeKeepsARowAboveTheTabBar() throws {
        let size = CGSize(width: 750, height: 304)
        let panes = try #require(JournalPanes(size: size, regularWidth: false, division: nil))
        let layout = HomeLayout(size: size, panes: panes)
        let viewport = layout.sheet.height - HomeLayout.barHeight
        let grid = StickerGridLayout(width: layout.sheet.width, height: viewport)
        #expect(viewport >= StickerGridLayout.topMargin + grid.row + StickerGridLayout.bottomMargin)
    }

    @Test(arguments: [297, 382, 455, 669])
    func dragAndLandingUseTheSameCells(width: Int) {
        let grid = StickerGridLayout(width: CGFloat(width))
        for index in 0..<13 {
            let center = grid.center(of: index)
            #expect(center.x == CGFloat(width) / 2)
            #expect(center.y == grid.row / 2 + CGFloat(index) * (grid.row + StickerGridLayout.spacing))
            #expect(grid.index(at: center, visibleTop: 0, count: 13) == index)
            #expect(center.x + grid.cell / 2 <= CGFloat(width) - StickerGridLayout.padding + 0.01)
        }
        #expect(grid.index(at: CGPoint(x: -90, y: -30), visibleTop: 1, count: 13) == 1)
        let pastLastRow = CGPoint(x: 2000, y: grid.center(of: 13).y)
        #expect(grid.index(at: pastLastRow, visibleTop: 0, count: 13) == 12)
        let tall = StickerGridLayout.stickerWidth(cell: grid.cell, aspect: 0.5)
        let wide = StickerGridLayout.stickerWidth(cell: grid.cell, aspect: 2)
        #expect(tall * 2 == wide)
    }

    @Test func aStickerStaysWhereItWasDroppedAcrossItsRow() {
        let row = LandingRow(frame: CGRect(x: 40, y: 200, width: 400, height: 276), cell: 320)
        let sticker = StickerGridLayout.stickerWidth(cell: 320, aspect: 0.5)
        #expect(row.landing(under: 180, sticker: sticker) == CGPoint(x: 180, y: 338))
        // dropped past either end, all of it still lands on the page
        #expect(row.landing(under: -500, sticker: sticker).x == 40 + StickerGridLayout.edge + sticker / 2)
        #expect(row.landing(under: 900, sticker: sticker).x == 440 - StickerGridLayout.edge - sticker / 2)
        // Home then draws it in the same place
        let grid = StickerGridLayout(width: 400)
        #expect(abs(40 + grid.x(across: row.across(180), aspect: 0.5) - 180) < 0.01)
        #expect(grid.x(across: 0.5, aspect: 2) == 200)
    }

    @Test func aShortGridFadesOnlyTheSpaceAboveTheLastSticker() {
        let grid = StickerGridLayout(width: 375, height: 208)
        #expect(grid.topFade(distance: 0, height: 208) == 20)
        #expect(grid.topFade(distance: 600, height: 208) == 90)
        #expect(grid.topFade(distance: 600, height: 370) == 96)
    }

    @Test func aLongDayKeepsTheSameStickerClearOfTheFadeAcrossFolds() throws {
        let book = StickerGridLayout(width: 371, height: 451)
        let focus = try #require(book.focusIndex(distance: 1750, height: 451, count: 60))
        #expect(focus == 7)
        for (width, height) in [(669.0, 345.0), (297, 248), (382, 245), (371, 451)] {
            let grid = StickerGridLayout(width: width, height: height)
            let distance = grid.offset(centering: focus, height: height)
            let center = StickerGridLayout.topMargin + grid.center(of: focus).y - distance
            #expect(center - grid.row / 2 >= grid.topFade(distance: distance, height: height))
            #expect(center + grid.row / 2 <= height - StickerGridLayout.bottomMargin)
            let first = try #require(grid.focusIndex(distance: distance, height: height, count: 60))
            #expect(first == focus)
        }
        #expect(book.focusIndex(distance: 0, height: 451, count: 60) == nil)
        #expect(book.focusIndex(distance: 200, height: 451, count: 0) == nil)
        #expect(book.focusIndex(distance: 20000, height: 451, count: 59) == 58)
    }
}
