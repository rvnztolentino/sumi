// Draws the Sumi app icon and writes it as an .icns file.
//
//   swift Scripts/make-icon.swift Sumi/AppIcon.icns [preview.png]
//
// The icon is drawn in code so it can be regenerated with only the Command Line Tools:
// no design app and no asset catalog, which would need Xcode's actool. Every size is drawn
// from the same vector shapes rather than scaled from one bitmap, so small sizes stay sharp.
//
// The design: a window, with a small player tucked into its bottom right corner ("sumi" is
// Japanese for corner), shyly looking out. Black on white, with light grey for the content
// lines so the player stays the focus.

import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Canvas the shapes below are laid out on. Apple's macOS icon grid: a 1024 point canvas with
/// an 824 point body, which leaves room for the shadow.
let canvas: CGFloat = 1024

let black = CGColor(gray: 0, alpha: 1)
let white = CGColor(gray: 1, alpha: 1)
let contentGrey = CGColor(gray: 0.82, alpha: 1)

func roundedRect(_ rect: CGRect, radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

/// Draws the icon into `context`, which is already scaled so the canvas is 1024 by 1024.
/// Core Graphics puts the origin at the bottom left, so larger y is higher up.
func drawIcon(in context: CGContext) {
    // Body: a white rounded square with a soft shadow and a faint edge, so it still reads on
    // a white desktop or Finder window.
    let body = roundedRect(CGRect(x: 100, y: 100, width: 824, height: 824), radius: 186)
    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -12), blur: 28,
                      color: CGColor(gray: 0, alpha: 0.28))
    context.addPath(body)
    context.setFillColor(white)
    context.fillPath()
    context.restoreGState()

    context.addPath(body)
    context.setStrokeColor(CGColor(gray: 0, alpha: 0.10))
    context.setLineWidth(3)
    context.strokePath()

    // Window outline.
    let window = CGRect(x: 192, y: 212, width: 640, height: 576)
    context.addPath(roundedRect(window, radius: 72))
    context.setStrokeColor(black)
    context.setLineWidth(40)
    context.strokePath()

    // Title bar dots.
    context.setFillColor(black)
    for x in [266.0, 320.0, 374.0] {
        context.fillEllipse(in: CGRect(x: x - 19, y: 712 - 19, width: 38, height: 38))
    }

    // Content lines: whatever you are working on, which the player stays out of.
    context.setStrokeColor(contentGrey)
    context.setLineWidth(34)
    context.setLineCap(.round)
    for (y, endX) in [(612.0, 706.0), (544.0, 610.0), (476.0, 380.0)] {
        context.move(to: CGPoint(x: 268, y: y))
        context.addLine(to: CGPoint(x: endX, y: y))
    }
    context.strokePath()

    // The player, tucked into the bottom right corner of the window.
    let player = CGRect(x: 446, y: 266, width: 332, height: 236)
    context.addPath(roundedRect(player, radius: 50))
    context.setFillColor(black)
    context.fillPath()

    // Its face: two eyes and a small smile, a little low and to the left, looking out
    // toward your work.
    let faceX = player.midX - 6
    let faceY = player.midY + 4
    context.setFillColor(white)
    for dx in [-50.0, 50.0] {
        context.fillEllipse(in: CGRect(x: faceX + dx - 17, y: faceY - 4, width: 34, height: 48))
    }
    context.setStrokeColor(white)
    context.setLineWidth(15)
    context.setLineCap(.round)
    context.addArc(center: CGPoint(x: faceX, y: faceY - 4), radius: 30,
                   startAngle: .pi * 1.18, endAngle: .pi * 1.82, clockwise: false)
    context.strokePath()
}

func renderPNG(pixels: Int, to url: URL) throws {
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
            data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { throw IconError.context }

    context.interpolationQuality = .high
    context.setShouldAntialias(true)
    context.scaleBy(x: CGFloat(pixels) / canvas, y: CGFloat(pixels) / canvas)
    drawIcon(in: context)

    guard let image = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(
            url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { throw IconError.write(url) }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { throw IconError.write(url) }
}

enum IconError: Error {
    case usage, context, write(URL), iconutil(Int32)
}

func main() throws {
    let arguments = CommandLine.arguments.dropFirst()
    guard let output = arguments.first else { throw IconError.usage }
    let icnsURL = URL(fileURLWithPath: output)

    let iconset = FileManager.default.temporaryDirectory
        .appendingPathComponent("AppIcon-\(UUID().uuidString).iconset")
    try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: iconset) }

    // The ten files iconutil expects: each point size at 1x and 2x.
    for points in [16, 32, 128, 256, 512] {
        try renderPNG(pixels: points,
                      to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
        try renderPNG(pixels: points * 2,
                      to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
    }

    let iconutil = Process()
    iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    iconutil.arguments = ["-c", "icns", iconset.path, "-o", icnsURL.path]
    try iconutil.run()
    iconutil.waitUntilExit()
    guard iconutil.terminationStatus == 0 else {
        throw IconError.iconutil(iconutil.terminationStatus)
    }
    print("Wrote \(icnsURL.path)")

    if let preview = arguments.dropFirst().first {
        try renderPNG(pixels: 1024, to: URL(fileURLWithPath: preview))
        print("Wrote \(preview)")
    }
}

do {
    try main()
} catch IconError.usage {
    FileHandle.standardError.write(
        "usage: swift Scripts/make-icon.swift <output.icns> [preview.png]\n".data(using: .utf8)!)
    exit(1)
} catch {
    FileHandle.standardError.write("make-icon: \(error)\n".data(using: .utf8)!)
    exit(1)
}
