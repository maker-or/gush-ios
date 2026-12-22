import XCTest
@testable import Gush

@MainActor
final class StickerSharingTests: XCTestCase {
    func testStickerExports() async throws {
        let samples: [(String, StickerKind)] = [
            ("icecream", .crayon("ice|cream")),
            ("hugs", .knit("warm|hugs")),
            ("laugh", .crayon("haha!")),
            ("day", .pastel("best day|ever")),
            ("pasta", .crayon("late|pasta"))
        ]
        for (name, kind) in samples {
            let data = await MessagesStickerPublisher.render(kind)
            let png = try XCTUnwrap(data)
            XCTAssertEqual(Array(png.prefix(8)), [137, 80, 78, 71, 13, 10, 26, 10])
            let attachment = XCTAttachment(data: png, uniformTypeIdentifier: "public.png")
            attachment.name = name + ".png"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }
}
