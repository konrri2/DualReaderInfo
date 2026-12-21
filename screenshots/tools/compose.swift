// Usage: swift compose.swift <out.png> <width> <height> <caption> <shotA.png> <labelA> <shotB.png> <labelB>
// Two landscape iPhone screenshots, each in a drawn iPhone frame, stacked on
// the green background under a caption, with a short label under each phone.
import AppKit

let a = CommandLine.arguments
guard a.count == 9, let W0 = Double(a[2]), let H0 = Double(a[3]) else {
    fatalError("usage: compose out.png width height caption a.png labelA b.png labelB")
}
let W = CGFloat(W0), H = CGFloat(H0)
let caption = a[4]
let shots = [(NSImage(contentsOfFile: a[5])!, a[6]), (NSImage(contentsOfFile: a[7])!, a[8])]

let out = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: out)
NSGraphicsContext.current!.imageInterpolation = .high

NSColor(srgbRed: 0.12, green: 0.30, blue: 0.22, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: W, height: H).fill()

func draw(_ string: String, size: CGFloat, weight: NSFont.Weight, alpha: CGFloat,
          centerY: CGFloat, width: CGFloat) {
    let para = NSMutableParagraphStyle()
    para.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: NSColor.white.withAlphaComponent(alpha),
        .paragraphStyle: para,
    ]
    let text = NSAttributedString(string: string, attributes: attrs)
    let b = text.boundingRect(with: NSSize(width: width, height: 10_000), options: [.usesLineFragmentOrigin])
    text.draw(with: NSRect(x: (W - width) / 2, y: centerY - b.height / 2, width: width, height: b.height),
              options: [.usesLineFragmentOrigin])
}

// Caption in the top band, as on the single-screen images.
let captionHeight = H * 0.16
draw(caption, size: W * 0.072, weight: .bold, alpha: 1,
     centerY: H - captionHeight / 2 - H * 0.005, width: W * 0.86)

// Phone geometry. The bezel is a dark rim around the screen; the screen
// keeps the device's rounded corners; the Dynamic Island sits on the left
// edge, where the top of the phone is when it is turned to the left.
let phoneW = W * 0.94
let bezel = phoneW * 0.022
let screenW = phoneW - 2 * bezel
let screenAspect: CGFloat = 1320.0 / 2868.0
let screenH = screenW * screenAspect
let phoneH = screenH + 2 * bezel
let screenRadius = screenH * 0.115
let phoneRadius = screenRadius + bezel

let labelSize = W * 0.046
let labelGap = H * 0.022          // phone to its label
let labelHeight = labelSize * 1.3
let blockH = phoneH + labelGap + labelHeight
// The space left under the caption is shared out evenly: above the first
// phone, between the two, and below the second.
let area = H - captionHeight
let between = (area - 2 * blockH) / 3
var top = area - between * 0.8 // a little closer to the caption than to the bottom

for (image, label) in shots {
    let phoneRect = NSRect(x: (W - phoneW) / 2, y: top - phoneH, width: phoneW, height: phoneH)

    // Shadow under the phone.
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.4)
    shadow.shadowBlurRadius = W * 0.025
    shadow.shadowOffset = NSSize(width: 0, height: -W * 0.008)
    shadow.set()
    NSColor(srgbRed: 0.08, green: 0.08, blue: 0.09, alpha: 1).setFill()
    NSBezierPath(roundedRect: phoneRect, xRadius: phoneRadius, yRadius: phoneRadius).fill()
    NSGraphicsContext.restoreGraphicsState()

    // A thin lighter edge, the metal band.
    let band = NSBezierPath(roundedRect: phoneRect.insetBy(dx: W * 0.002, dy: W * 0.002),
                            xRadius: phoneRadius, yRadius: phoneRadius)
    band.lineWidth = W * 0.004
    NSColor(srgbRed: 0.42, green: 0.42, blue: 0.45, alpha: 1).setStroke()
    band.stroke()

    // The screen.
    let screenRect = phoneRect.insetBy(dx: bezel, dy: bezel)
    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(roundedRect: screenRect, xRadius: screenRadius, yRadius: screenRadius).addClip()
    image.draw(in: screenRect, from: .zero, operation: .sourceOver, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()

    // Dynamic Island, on the left edge of the screen.
    let islandLong = screenH * 0.28
    let islandShort = islandLong * 0.30
    let islandRect = NSRect(x: screenRect.minX + screenH * 0.03,
                            y: screenRect.midY - islandLong / 2,
                            width: islandShort, height: islandLong)
    NSColor.black.setFill()
    NSBezierPath(roundedRect: islandRect, xRadius: islandShort / 2, yRadius: islandShort / 2).fill()

    draw(label, size: labelSize, weight: .semibold, alpha: 0.92,
         centerY: phoneRect.minY - labelGap - labelHeight / 2, width: W * 0.9)

    top -= blockH + between
}

NSGraphicsContext.restoreGraphicsState()
// No alpha channel: App Store Connect wants opaque images.
let cg = out.cgImage!
let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
try! NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
    .write(to: URL(fileURLWithPath: a[1]))
