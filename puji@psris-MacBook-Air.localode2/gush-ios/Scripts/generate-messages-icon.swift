import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Run at the repository root with: xcrun swift Scripts/generate-messages-icon.swift
// The Messages icon uses the existing Gush wordmark and original green in Apple's icon slots.
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
let glyphURL = root.appending(path: "Gush/Assets.xcassets/SplashGlyph.imageset/SplashGlyph@3x.png")
let catalog = root.appending(path: "GushMessages/Assets.xcassets", directoryHint: .isDirectory)
let icons = catalog.appending(path: "iMessage App Icon.stickersiconset", directoryHint: .isDirectory)
let slots: [(String, Int, Int, Int)] = [
    ("iphone", 29, 29, 2), ("iphone", 29, 29, 3), ("iphone", 60, 45, 2), ("iphone", 60, 45, 3),
    ("ipad", 29, 29, 2), ("ipad", 67, 50, 2), ("ipad", 74, 55, 2),
    ("universal", 27, 20, 2), ("universal", 27, 20, 3), ("universal", 32, 24, 2), ("universal", 32, 24, 3),
    ("ios-marketing", 1024, 768, 1),
]
let source = CGImageSourceCreateWithURL(glyphURL as CFURL, nil)!
let glyph = CGImageSourceCreateImageAtIndex(source, 0, nil)!
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let info: [String: Any] = ["author": "xcode", "version": 1]
try FileManager.default.createDirectory(at: icons, withIntermediateDirectories: true)
var images: [[String: String]] = []
for (idiom, width, height, scale) in slots {
    let w = width * scale, h = height * scale
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                        space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    ctx.setFillColor(red: 0.00490, green: 0.18584, blue: 0.00061, alpha: 1)
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    ctx.interpolationQuality = .high
    let fit = min(CGFloat(w) * 0.73 / CGFloat(glyph.width), CGFloat(h) * 0.7 / CGFloat(glyph.height))
    let gw = CGFloat(glyph.width) * fit, gh = CGFloat(glyph.height) * fit
    ctx.draw(glyph, in: CGRect(x: (CGFloat(w) - gw) / 2, y: (CGFloat(h) - gh) / 2, width: gw, height: gh))
    let name = "\(idiom)-\(w)x\(h).png"
    let file = icons.appending(path: name)
    let destination = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, ctx.makeImage()!, nil)
    guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
    var image = ["filename": name, "idiom": idiom, "size": "\(width)x\(height)", "scale": "\(scale)x"]
    if idiom == "universal" || idiom == "ios-marketing" { image["platform"] = "ios" }
    images.append(image)
}

func json(_ object: [String: Any], to directory: URL) throws {
    var data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
    data.append(10)
    try data.write(to: directory.appending(path: "Contents.json"))
}
try json(["info": info], to: catalog)
try json(["images": images, "info": info], to: icons)
