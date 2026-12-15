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

    @Test(arguments: [2, 3, 4, 5])
    func splitViewFitsTheTopRowWithoutChangingStickerSize(goal: Int) {
        let size = CGSize(width: 385, height: 611)
        let layout = HomeLayout(size: size, panes: nil, goal: goal)
        let viewport = layout.sheet.height - HomeLayout.barHeight
        #expect(layout.grid.columns == 2)
        #expect(layout.grid.cell == 172.5)
        #expect(viewport >= StickerGridLayout.topMargin + layout.grid.row + StickerGridLayout.bottomMargin)
        // the status row and every pebble, with the bonus pebble's room, stay above the stickers
        #expect(layout.ticket.height >= HomeLayout.statusHeight + DayPebbles.height(goal: goal))
    }

    @Test func aTinyWindowStillKeepsTheStatusAndARow() {
        let size = CGSize(width: 320, height: 420)
        let layout = HomeLayout(size: size, panes: nil, goal: 5)
        #expect(layout.ticket.height >= HomeLayout.statusHeight)
        #expect(layout.sheet.height - HomeLayout.barHeight
                >= StickerGridLayout.topMargin + layout.grid.row + StickerGridLayout.bottomMargin)
    }

    @Test func sideToolbarsCanMoveTheFoldOffCenter() throws {
        let size = CGSize(width: 867, height: 611)
        for x in [372.0, 456.0] {
            let divider = CGRect(x: x, y: -20, width: 40, height: 680)
            let panes = try #require(JournalPanes(size: size, regularWidth: true, division: divider))
            let layout = HomeLayout(size: size, panes: panes, goal: 5)
            #expect(layout.sideBySide)
            #expect(layout.ticket.maxX == divider.minX)
            #expect(layout.sheet.minX == divider.maxX)
            #expect(layout.sheet.maxX == size.width)
            #expect(layout.grid.columns == 2)
            #expect(layout.grid == StickerGridLayout(width: layout.sheet.width))
        }
    }

    @Test func tabletopKeepsArtworkAboveAndAllFourColumnsBelow() throws {
        let size = CGSize(width: 669, height: 835)
        let fold = CGRect(x: -10, y: 373, width: 690, height: 40)
        let panes = try #require(JournalPanes(size: size, regularWidth: true, division: fold))
        let layout = HomeLayout(size: size, panes: panes, goal: 5)
        #expect(!layout.sideBySide)
        #expect(layout.ticket.maxY == fold.minY)
        #expect(layout.sheet.minY == fold.maxY)
        #expect(layout.sheet.maxY == size.height)
        #expect(layout.grid.columns == 4)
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
        let layout = HomeLayout(size: size, panes: panes, goal: 5)
        let viewport = layout.sheet.height - HomeLayout.barHeight
        #expect(viewport >= StickerGridLayout.topMargin + layout.grid.row + StickerGridLayout.bottomMargin)
    }

    @Test(arguments: [297, 382, 455, 669])
    func dragAndLandingUseTheSameCells(width: Int) {
        let grid = StickerGridLayout(width: CGFloat(width))
        for index in 0..<13 {
            let center = grid.center(of: index)
            #expect(grid.index(at: center, visibleTop: 0, count: 13) == index)
            #expect(center.x + grid.cell / 2 <= CGFloat(width) - StickerGridLayout.padding + 0.01)
        }
        #expect(grid.index(at: CGPoint(x: -90, y: -30), visibleTop: 1, count: 13) == grid.columns)
        #expect(grid.index(at: CGPoint(x: 2000, y: 2000), visibleTop: 0, count: 13) == 12)
        let tall = StickerGridLayout.stickerWidth(cell: grid.cell, aspect: 0.5)
        let wide = StickerGridLayout.stickerWidth(cell: grid.cell, aspect: 2)
        #expect(tall * 2 == wide)
    }

    @Test func aShortGridFadesOnlyTheSpaceAboveTheLastSticker() {
        let grid = StickerGridLayout(width: 375)
        #expect(grid.topFade(distance: 0, height: 208) == 20)
        #expect(grid.topFade(distance: 600, height: 208) == 75)
        #expect(grid.topFade(distance: 600, height: 370) == 96)
    }

    @Test func aLongDayKeepsTheSameStickerClearOfTheFadeAcrossFolds() throws {
        let book = StickerGridLayout(width: 371)
        let focus = try #require(book.focusIndex(distance: 1750, height: 451, count: 60))
        #expect(focus == 30)
        for (width, height) in [(669.0, 345.0), (297, 248), (382, 245), (371, 451)] {
            let grid = StickerGridLayout(width: width)
            let distance = grid.offset(centering: focus, height: height)
            let center = StickerGridLayout.topMargin + grid.center(of: focus).y - distance
            #expect(center - grid.row / 2 >= grid.topFade(distance: distance, height: height))
            #expect(center + grid.row / 2 <= height - StickerGridLayout.bottomMargin)
            let first = try #require(grid.focusIndex(distance: distance, height: height, count: 60))
            #expect((first..<(first + grid.columns)).contains(focus))
        }
        #expect(book.focusIndex(distance: 0, height: 451, count: 60) == nil)
        #expect(book.focusIndex(distance: 200, height: 451, count: 0) == nil)
        #expect(book.focusIndex(distance: 6000, height: 451, count: 59) == 58)
    }
}
