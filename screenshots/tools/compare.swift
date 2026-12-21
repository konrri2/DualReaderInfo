// Usage: swift compare.swift <out.png> <width> <height> <split|pair|stagger|mixed> <caption> <a.png> <labelA> <b.png> <labelB>
// A comparison image of two portrait iPhone screenshots on the green background
// under a caption.
//   split: one phone whose screen is cut on the diagonal: A fills the upper left,
//          B the lower right. Label A sits above the phone on the left, label B
//          below it on the right. Best for the same screen in two looks (themes).
//   pair:  two phones side by side, slightly tilted and staggered, the right one
//          in front, each with its label under it. Best for two different modes.
//   stagger: two LANDSCAPE shots, tilted opposite ways and shifted left and
//          right, labels in pills on opposite sides.
//   mixed: A is portrait, B is landscape: the portrait phone stands at the top
//          left, the landscape phone overlaps its lower part from the right.
import AppKit

let a = CommandLine.arguments
guard a.count == 10, let W0 = Double(a[2]), let H0 = Double(a[3]), ["split", "pair", "stagger", "mixed"].contains(a[4]) else {
    fatalError("usage: compare out.png width height split|pair|stagger|mixed caption a.png labelA b.png labelB")
}
let W = CGFloat(W0), H = CGFloat(H0)
let mode = a[4], caption = a[5]
let imgA = NSImage(contentsOfFile: a[6])!, labelA = a[7]
let imgB = NSImage(contentsOfFile: a[8])!, labelB = a[9]

let out = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: out)
NSGraphicsContext.current!.imageInterpolation = .high

let green = NSColor(srgbRed: 0.12, green: 0.30, blue: 0.22, alpha: 1)
green.setFill()
NSRect(x: 0, y: 0, width: W, height: H).fill()

func attributed(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor,
                align: NSTextAlignment) -> NSAttributedString {
    let para = NSMutableParagraphStyle()
    para.alignment = align
    return NSAttributedString(string: s, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color, .paragraphStyle: para,
    ])
}

// Caption in the top band, as on the single-screen images.
let captionHeight = H * 0.16
do {
    let t = attributed(caption, size: W * 0.072, weight: .bold, color: .white, align: .center)
    let tw = W * 0.86
    let b = t.boundingRect(with: NSSize(width: tw, height: 10_000), options: [.usesLineFragmentOrigin])
    let cy = H - captionHeight / 2 - H * 0.005
    t.draw(with: NSRect(x: (W - tw) / 2, y: cy - b.height / 2, width: tw, height: b.height),
           options: [.usesLineFragmentOrigin])
}

// A label in a white pill with green text. `anchor` is where the pill's
// left edge (align .left), centre (.center) or right edge (.right) goes.
func pill(_ s: String, size: CGFloat, x: CGFloat, centerY: CGFloat, align: NSTextAlignment) {
    let t = attributed(s, size: size, weight: .semibold, color: green, align: .left)
    let b = t.boundingRect(with: NSSize(width: 10_000, height: 10_000), options: [.usesLineFragmentOrigin])
    let padX = size * 0.75, padY = size * 0.42
    let pw = b.width + 2 * padX, ph = b.height + 2 * padY
    let px: CGFloat = align == .left ? x : align == .right ? x - pw : x - pw / 2
    let r = NSRect(x: px, y: centerY - ph / 2, width: pw, height: ph)
    NSGraphicsContext.saveGraphicsState()
    let sh = NSShadow()
    sh.shadowColor = NSColor.black.withAlphaComponent(0.25)
    sh.shadowBlurRadius = size * 0.4
    sh.shadowOffset = NSSize(width: 0, height: -size * 0.1)
    sh.set()
    NSColor.white.setFill()
    NSBezierPath(roundedRect: r, xRadius: ph / 2, yRadius: ph / 2).fill()
    NSGraphicsContext.restoreGraphicsState()
    t.draw(with: NSRect(x: r.minX + padX, y: r.minY + padY, width: b.width + 1, height: b.height),
           options: [.usesLineFragmentOrigin])
}

// A phone of the given width (its long side when landscape) with its
// bottom-left at the origin of the current transform. `drawScreen` fills the
// screen rect (already clipped). Landscape phones have the Dynamic Island on
// the left edge, where the top of the phone is when turned to the left.
let screenAspect: CGFloat = 2868.0 / 1320.0
func phoneSize(width: CGFloat, landscape: Bool = false) -> NSSize {
    if landscape {
        let bezel = width * 0.016
        return NSSize(width: width, height: (width - 2 * bezel) / screenAspect + 2 * bezel)
    }
    let bezel = width * 0.035
    return NSSize(width: width, height: (width - 2 * bezel) * screenAspect + 2 * bezel)
}
func drawPhone(width phoneW: CGFloat, landscape: Bool = false, drawScreen: (NSRect) -> Void) {
    let size = phoneSize(width: phoneW, landscape: landscape)
    let bezel = phoneW * (landscape ? 0.016 : 0.035)
    let phoneRect = NSRect(origin: .zero, size: size)
    let screenRect = phoneRect.insetBy(dx: bezel, dy: bezel)
    let short = min(screenRect.width, screenRect.height)
    let screenRadius = short * 0.13
    let phoneRadius = screenRadius + bezel

    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.45)
    shadow.shadowBlurRadius = W * 0.03
    shadow.shadowOffset = NSSize(width: 0, height: -W * 0.01)
    shadow.set()
    NSColor(srgbRed: 0.08, green: 0.08, blue: 0.09, alpha: 1).setFill()
    NSBezierPath(roundedRect: phoneRect, xRadius: phoneRadius, yRadius: phoneRadius).fill()
    NSGraphicsContext.restoreGraphicsState()

    let band = NSBezierPath(roundedRect: phoneRect.insetBy(dx: W * 0.002, dy: W * 0.002),
                            xRadius: phoneRadius, yRadius: phoneRadius)
    band.lineWidth = W * 0.004
    NSColor(srgbRed: 0.42, green: 0.42, blue: 0.45, alpha: 1).setStroke()
    band.stroke()

    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(roundedRect: screenRect, xRadius: screenRadius, yRadius: screenRadius).addClip()
    drawScreen(screenRect)
    NSGraphicsContext.restoreGraphicsState()

    // Dynamic Island.
    let islandLong = short * 0.29, islandShort = islandLong * 0.30
    let inset = short * 0.035
    let island = landscape
        ? NSRect(x: screenRect.minX + inset, y: screenRect.midY - islandLong / 2, width: islandShort, height: islandLong)
        : NSRect(x: screenRect.midX - islandLong / 2, y: screenRect.maxY - inset - islandShort, width: islandLong, height: islandShort)
    NSColor.black.setFill()
    NSBezierPath(roundedRect: island, xRadius: islandShort / 2, yRadius: islandShort / 2).fill()
}

func placed(_ img: NSImage, width: CGFloat, landscape: Bool, x: CGFloat, y: CGFloat, tilt: CGFloat = 0) {
    let ps = phoneSize(width: width, landscape: landscape)
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: x + ps.width / 2, yBy: y + ps.height / 2)
    t.rotate(byDegrees: tilt)
    t.translateX(by: -ps.width / 2, yBy: -ps.height / 2)
    t.concat()
    drawPhone(width: width, landscape: landscape) { r in img.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1) }
    NSGraphicsContext.restoreGraphicsState()
}

let labelSize = W * 0.044

if mode == "split" {
    let labelRow = H * 0.065
    let avail = H - captionHeight - 2 * labelRow - H * 0.01
    var phoneW = W * 0.78
    if phoneSize(width: phoneW).height > avail { phoneW *= avail / phoneSize(width: phoneW).height }
    let ps = phoneSize(width: phoneW)
    let x0 = (W - ps.width) / 2
    let y0 = (H - captionHeight - ps.height) / 2
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform(); t.translateX(by: x0, yBy: y0); t.concat()
    drawPhone(width: phoneW) { r in
        imgA.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1)
        // The cut runs from low on the left edge to high on the right edge,
        // so each half keeps a good share of its own screen.
        let p1 = NSPoint(x: r.minX, y: r.minY + r.height * 0.36)
        let p2 = NSPoint(x: r.maxX, y: r.minY + r.height * 0.64)
        let lower = NSBezierPath()
        lower.move(to: NSPoint(x: r.minX, y: r.minY)); lower.line(to: p1); lower.line(to: p2)
        lower.line(to: NSPoint(x: r.maxX, y: r.minY)); lower.close()
        NSGraphicsContext.saveGraphicsState()
        lower.addClip()
        imgB.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        let cut = NSBezierPath(); cut.move(to: p1); cut.line(to: p2)
        cut.lineWidth = W * 0.008
        NSColor.white.setStroke()
        cut.stroke()
    }
    NSGraphicsContext.restoreGraphicsState()
    pill(labelA, size: labelSize, x: x0 + W * 0.01, centerY: y0 + ps.height + labelRow / 2 + H * 0.004, align: .left)
    pill(labelB, size: labelSize, x: x0 + ps.width - W * 0.01, centerY: y0 - labelRow / 2 - H * 0.004, align: .right)
} else if mode == "stagger" {
    let phoneW = W * 0.9
    let ps = phoneSize(width: phoneW, landscape: true)
    let pillGap = H * 0.045
    let area = H - captionHeight
    let between = H * 0.05
    let blockH = 2 * (ps.height + pillGap) + between
    let top = area - (area - blockH) / 2
    let y1 = top - ps.height
    let y2 = y1 - pillGap - between - ps.height
    placed(imgA, width: phoneW, landscape: true, x: W * 0.03, y: y1, tilt: 3)
    placed(imgB, width: phoneW, landscape: true, x: W * 0.07, y: y2, tilt: -3)
    pill(labelA, size: labelSize, x: W * 0.93, centerY: y1 - pillGap * 0.75, align: .right)
    pill(labelB, size: labelSize, x: W * 0.07, centerY: y2 - pillGap * 0.75, align: .left)
} else if mode == "mixed" {
    let pW = W * 0.58
    let pS = phoneSize(width: pW)
    let lW = W * 0.9
    let lS = phoneSize(width: lW, landscape: true)
    let area = H - captionHeight
    let pTop = area - H * 0.035
    let pX = W * 0.06
    placed(imgA, width: pW, landscape: false, x: pX, y: pTop - pS.height, tilt: 0)
    let lY = H * 0.08
    placed(imgB, width: lW, landscape: true, x: W * 0.05, y: lY)
    pill(labelA, size: labelSize, x: pX + pW + W * 0.04, centerY: pTop - pS.height * 0.30, align: .left)
    pill(labelB, size: labelSize, x: W * 0.95, centerY: lY - H * 0.035, align: .right)
} else {
    let phoneW = W * 0.53
    let ps = phoneSize(width: phoneW)
    let stagger = H * 0.045
    let labelGap = H * 0.05
    let blockH = ps.height + stagger + labelGap
    let topY = H - captionHeight - (H - captionHeight - blockH) / 2 + H * 0.01   // top of the left phone
    let spots: [(NSImage, String, CGFloat, CGFloat, CGFloat)] = [
        // image, label, centre x, top y, tilt degrees
        (imgA, labelA, W * 0.285, topY, 4),
        (imgB, labelB, W * 0.715, topY - stagger, -4),
    ]
    for (img, _, cx, top, tilt) in spots {
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform()
        t.translateX(by: cx, yBy: top - ps.height / 2)
        t.rotate(byDegrees: tilt)
        t.translateX(by: -ps.width / 2, yBy: -ps.height / 2)
        t.concat()
        drawPhone(width: phoneW) { r in img.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1) }
        NSGraphicsContext.restoreGraphicsState()
    }
    for (_, label, cx, top, _) in spots {
        pill(label, size: labelSize, x: cx, centerY: top - ps.height - labelGap * 0.55, align: .center)
    }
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
