import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

func srgb(_ hex: UInt32, alpha: CGFloat = 1.0) -> CGColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [r, g, b, alpha])!
}

func roundedRectPath(_ rect: CGRect, radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func sheetPath(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, r: CGFloat, fold: CGFloat) -> CGPath {
    // CoreGraphics y grows upward.
    let p = CGMutablePath()
    p.move(to: CGPoint(x: x + r, y: y))
    p.addLine(to: CGPoint(x: x + w - r, y: y))
    p.addArc(tangent1End: CGPoint(x: x + w, y: y), tangent2End: CGPoint(x: x + w, y: y + r), radius: r)
    p.addLine(to: CGPoint(x: x + w, y: y + h - fold))
    p.addLine(to: CGPoint(x: x + w - fold, y: y + h))
    p.addLine(to: CGPoint(x: x + r, y: y + h))
    p.addArc(tangent1End: CGPoint(x: x, y: y + h), tangent2End: CGPoint(x: x, y: y + h - r), radius: r)
    p.addLine(to: CGPoint(x: x, y: y + r))
    p.addArc(tangent1End: CGPoint(x: x, y: y), tangent2End: CGPoint(x: x + r, y: y), radius: r)
    p.closeSubpath()
    return p
}

func foldPath(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, fold: CGFloat, r: CGFloat) -> CGPath {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: x + w - fold, y: y + h))
    p.addLine(to: CGPoint(x: x + w - fold, y: y + h - fold + r))
    p.addArc(
        tangent1End: CGPoint(x: x + w - fold, y: y + h - fold),
        tangent2End: CGPoint(x: x + w - fold + r, y: y + h - fold),
        radius: r
    )
    p.addLine(to: CGPoint(x: x + w, y: y + h - fold))
    p.closeSubpath()
    return p
}

func renderIcon(size: Int, outURL: URL) throws {
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        throw NSError(domain: "make_icon", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create CGContext"])
    }

    let s = CGFloat(size) / 1024.0
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.scaleBy(x: s, y: s)

    // macOS rounded tile (centered, inset 100pt on 1024 canvas).
    let tileRect = CGRect(x: 100, y: 100, width: 824, height: 824)
    let tilePath = roundedRectPath(tileRect, radius: 185)

    // Subtle tile drop shadow.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 24, color: srgb(0x000000, alpha: 0.35))
    ctx.addPath(tilePath)
    ctx.setFillColor(srgb(0x14161C))
    ctx.fillPath()
    ctx.restoreGState()

    // Tile gradient fill.
    ctx.saveGState()
    ctx.addPath(tilePath)
    ctx.clip()
    let tileGrad = CGGradient(
        colorsSpace: cs,
        colors: [srgb(0x232631), srgb(0x12141A)] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        tileGrad,
        start: CGPoint(x: 512, y: 924),
        end: CGPoint(x: 512, y: 100),
        options: []
    )
    ctx.restoreGState()

    // Subtle 1px inner border highlight.
    ctx.saveGState()
    let borderPath = roundedRectPath(tileRect.insetBy(dx: 2, dy: 2), radius: 183)
    ctx.addPath(borderPath)
    ctx.setStrokeColor(srgb(0xFFFFFF, alpha: 0.10))
    ctx.setLineWidth(4)
    ctx.strokePath()
    ctx.restoreGState()

    // Document sheet (in CG y-up coords: y=236 bottom, y=788 top).
    let docX: CGFloat = 292
    let docY: CGFloat = 236
    let docW: CGFloat = 440
    let docH: CGFloat = 552
    let docR: CGFloat = 34
    let docFold: CGFloat = 118
    let doc = sheetPath(x: docX, y: docY, w: docW, h: docH, r: docR, fold: docFold)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 32, color: srgb(0x000000, alpha: 0.45))
    ctx.addPath(doc)
    ctx.setFillColor(srgb(0xF5F3EE))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(doc)
    ctx.clip()
    let sheetGrad = CGGradient(
        colorsSpace: cs,
        colors: [srgb(0xF9F7F3), srgb(0xE8E4DB)] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        sheetGrad,
        start: CGPoint(x: 512, y: docY + docH),
        end: CGPoint(x: 512, y: docY),
        options: []
    )
    ctx.restoreGState()

    // Folded corner dog-ear.
    let ear = foldPath(x: docX, y: docY, w: docW, h: docH, fold: docFold, r: 28)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: -4, height: -6), blur: 10, color: srgb(0x000000, alpha: 0.14))
    ctx.addPath(ear)
    ctx.setFillColor(srgb(0xD5D1C8))
    ctx.fillPath()
    ctx.restoreGState()

    // Convert SVG y-down coordinate to CG y-up coordinate.
    func cy(_ svgY: CGFloat) -> CGFloat { 1024.0 - svgY }

    // Minimalist blue Markdown # mark.
    ctx.saveGState()
    ctx.setStrokeColor(srgb(0x5A8DEE))
    ctx.setLineWidth(18)
    ctx.setLineCap(.round)
    let strokes: [(CGPoint, CGPoint)] = [
        (CGPoint(x: 372, y: cy(436)), CGPoint(x: 360, y: cy(512))),
        (CGPoint(x: 408, y: cy(436)), CGPoint(x: 396, y: cy(512))),
        (CGPoint(x: 348, y: cy(460)), CGPoint(x: 420, y: cy(460))),
        (CGPoint(x: 342, y: cy(490)), CGPoint(x: 414, y: cy(490))),
    ]
    for (a, b) in strokes {
        ctx.move(to: a)
        ctx.addLine(to: b)
    }
    ctx.strokePath()
    ctx.restoreGState()

    // Heading line beside #.
    func drawBar(svgX: CGFloat, svgY: CGFloat, w: CGFloat, h: CGFloat, color: UInt32) {
        let rect = CGRect(x: svgX, y: cy(svgY + h), width: w, height: h)
        ctx.addPath(roundedRectPath(rect, radius: h * 0.5))
        ctx.setFillColor(srgb(color))
        ctx.fillPath()
    }

    drawBar(svgX: 454, svgY: 458, w: 194, h: 32, color: 0x232732)
    drawBar(svgX: 352, svgY: 566, w: 316, h: 22, color: 0x8C92A0)
    drawBar(svgX: 352, svgY: 622, w: 276, h: 22, color: 0xA2A7B3)
    drawBar(svgX: 352, svgY: 678, w: 196, h: 22, color: 0xB4B8C2)

    guard let image = ctx.makeImage(),
          let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "make_icon", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to write PNG"])
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        throw NSError(domain: "make_icon", code: 3, userInfo: [NSLocalizedDescriptionKey: "CGImageDestinationFinalize failed"])
    }
}

let fm = FileManager.default
let root = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().deletingLastPathComponent()
let assetsDir = root.appendingPathComponent("assets")
let iconsetDir = fm.temporaryDirectory.appendingPathComponent("markdown-b-\(UUID().uuidString).iconset")
let icnsURL = assetsDir.appendingPathComponent("AppIcon.icns")

try fm.createDirectory(at: iconsetDir, withIntermediateDirectories: true)
defer { try? fm.removeItem(at: iconsetDir) }

let specs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

for (name, px) in specs {
    try renderIcon(size: px, outURL: iconsetDir.appendingPathComponent(name))
}

let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", iconsetDir.path, "-o", icnsURL.path]
try proc.run()
proc.waitUntilExit()
if proc.terminationStatus != 0 {
    throw NSError(domain: "make_icon", code: Int(proc.terminationStatus), userInfo: [NSLocalizedDescriptionKey: "iconutil failed"])
}

if CommandLine.arguments.count > 1 {
    let previewURL = URL(fileURLWithPath: CommandLine.arguments[1])
    try renderIcon(size: 512, outURL: previewURL)
}

print("ok: generated \(icnsURL.path)")
