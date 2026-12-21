// Usage: swift ipad.swift <out.png> <width> <height> <split|pair|mixed|stack|duo> <caption> <a.png> <labelA> <b.png> <labelB>
// Comparison images for the iPad 13" slot (2752 × 2064 landscape or 2064 × 2752
// portrait) on the green background under a caption. iPads are drawn with an
// even bezel and rounded corners; the shape of each comes from its screenshot.
//   split: one iPad cut on the diagonal: A upper left, B lower right. For the
//          same screen in two looks (themes).
//   pair:  two iPads overlapping, tilted opposite ways, A behind at the upper
//          left, B in front at the lower right.
//   mixed: A (landscape) on the left, B (portrait) standing in front of it on
//          the right. For showing both orientations.
//   stack: two iPads one above the other, for a portrait canvas.
//   duo:   two iPads side by side without overlap, so a menu in the middle of
//          either screen stays in view.
import AppKit

let a = CommandLine.arguments
guard a.count == 10, let W0 = Double(a[2]), let H0 = Double(a[3]),
      ["split", "pair", "mixed", "stack", "duo"].contains(a[4]) else {
    fatalError("usage: ipad out.png width height split|pair|mixed|stack|duo caption a.png labelA b.png labelB")
}
let W = CGFloat(W0), H = CGFloat(H0)
let mode = a[4], caption = a[5]
let imgA = NSImage(contentsOfFile: a[6])!, labelA = a[7]
let imgB = NSImage(contentsOfFile: a[8])!, labelB = a[9]
let landscapeCanvas = W > H
let unit = min(W, H)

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

// Caption in the top band, sized as frame.swift sizes it.
let captionHeight = H * (landscapeCanvas ? 0.17 : 0.14)
do {
    let size = landscapeCanvas ? H * 0.052 : W * 0.06
    let t = attributed(caption, size: size, weight: .bold, color: .white, align: .center)
    let tw = W * 0.86
    let b = t.boundingRect(with: NSSize(width: tw, height: 10_000), options: [.usesLineFragmentOrigin])
    let cy = H - captionHeight / 2 - H * 0.005
    t.draw(with: NSRect(x: (W - tw) / 2, y: cy - b.height / 2, width: tw, height: b.height),
           options: [.usesLineFragmentOrigin])
}

let labelSize = unit * 0.034
func pill(_ s: String, x: CGFloat, centerY: CGFloat, align: NSTextAlignment) {
    let t = attributed(s, size: labelSize, weight: .semibold, color: green, align: .left)
    let b = t.boundingRect(with: NSSize(width: 10_000, height: 10_000), options: [.usesLineFragmentOrigin])
    let padX = labelSize * 0.75, padY = labelSize * 0.42
    let pw = b.width + 2 * padX, ph = b.height + 2 * padY
    let px: CGFloat = align == .left ? x : align == .right ? x - pw : x - pw / 2
    let r = NSRect(x: px, y: centerY - ph / 2, width: pw, height: ph)
    NSGraphicsContext.saveGraphicsState()
    let sh = NSShadow()
    sh.shadowColor = NSColor.black.withAlphaComponent(0.25)
    sh.shadowBlurRadius = labelSize * 0.4
    sh.shadowOffset = NSSize(width: 0, height: -labelSize * 0.1)
    sh.set()
    NSColor.white.setFill()
    NSBezierPath(roundedRect: r, xRadius: ph / 2, yRadius: ph / 2).fill()
    NSGraphicsContext.restoreGraphicsState()
    t.draw(with: NSRect(x: r.minX + padX, y: r.minY + padY, width: b.width + 1, height: b.height),
           options: [.usesLineFragmentOrigin])
}

func aspect(_ img: NSImage) -> CGFloat {
    let rep = img.representations.first!
    return CGFloat(rep.pixelsWide) / CGFloat(rep.pixelsHigh)
}

// An iPad sized to the given width, with its screen's aspect from `img`.
func padSize(_ img: NSImage, width: CGFloat) -> NSSize {
    let bezel = width * 0.022
    return NSSize(width: width, height: (width - 2 * bezel) / aspect(img) + 2 * bezel)
}

func drawPad(_ img: NSImage, width: CGFloat, screen: ((NSRect) -> Void)? = nil) {
    let size = padSize(img, width: width)
    let bezel = width * 0.022
    let rect = NSRect(origin: .zero, size: size)
    let screenRect = rect.insetBy(dx: bezel, dy: bezel)
    let screenRadius = min(screenRect.width, screenRect.height) * 0.025
    let radius = screenRadius + bezel

    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.45)
    shadow.shadowBlurRadius = unit * 0.03
    shadow.shadowOffset = NSSize(width: 0, height: -unit * 0.01)
    shadow.set()
    NSColor(srgbRed: 0.08, green: 0.08, blue: 0.09, alpha: 1).setFill()
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
    NSGraphicsContext.restoreGraphicsState()

    let band = NSBezierPath(roundedRect: rect.insetBy(dx: unit * 0.0015, dy: unit * 0.0015),
                            xRadius: radius, yRadius: radius)
    band.lineWidth = unit * 0.003
    NSColor(srgbRed: 0.42, green: 0.42, blue: 0.45, alpha: 1).setStroke()
    band.stroke()

    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(roundedRect: screenRect, xRadius: screenRadius, yRadius: screenRadius).addClip()
    if let screen { screen(screenRect) } else {
        img.draw(in: screenRect, from: .zero, operation: .sourceOver, fraction: 1)
    }
    NSGraphicsContext.restoreGraphicsState()
}

// Draws an iPad with its bottom-left corner at (x, y), turned by `tilt` about
// its centre.
func placed(_ img: NSImage, width: CGFloat, x: CGFloat, y: CGFloat, tilt: CGFloat = 0,
            screen: ((NSRect) -> Void)? = nil) {
    let s = padSize(img, width: width)
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: x + s.width / 2, yBy: y + s.height / 2)
    t.rotate(byDegrees: tilt)
    t.translateX(by: -s.width / 2, yBy: -s.height / 2)
    t.concat()
    drawPad(img, width: width, screen: screen)
    NSGraphicsContext.restoreGraphicsState()
}

let area = H - captionHeight            // the space under the caption
let labelRow = labelSize * 2.6

switch mode {
case "split":
    // As large as fits with a label row above and below.
    var w = W * 0.86
    let avail = area - 2 * labelRow
    if padSize(imgA, width: w).height > avail { w *= avail / padSize(imgA, width: w).height }
    let s = padSize(imgA, width: w)
    let x0 = (W - s.width) / 2, y0 = (area - s.height) / 2
    placed(imgA, width: w, x: x0, y: y0) { r in
        imgA.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1)
        let p1 = NSPoint(x: r.minX + r.width * 0.30, y: r.minY)
        let p2 = NSPoint(x: r.minX + r.width * 0.70, y: r.maxY)
        let lower = NSBezierPath()
        lower.move(to: p1); lower.line(to: p2)
        lower.line(to: NSPoint(x: r.maxX, y: r.maxY)); lower.line(to: NSPoint(x: r.maxX, y: r.minY)); lower.close()
        NSGraphicsContext.saveGraphicsState()
        lower.addClip()
        imgB.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        let cut = NSBezierPath(); cut.move(to: p1); cut.line(to: p2)
        cut.lineWidth = unit * 0.006
        NSColor.white.setStroke()
        cut.stroke()
    }
    pill(labelA, x: x0 + unit * 0.01, centerY: y0 + s.height + labelRow / 2, align: .left)
    pill(labelB, x: x0 + s.width - unit * 0.01, centerY: y0 - labelRow / 2, align: .right)

case "pair":
    // Each iPad takes about two thirds of the width; B overlaps A's lower right.
    let w = W * (landscapeCanvas ? 0.62 : 0.78)
    let sA = padSize(imgA, width: w), sB = padSize(imgB, width: w)
    let xA = W * 0.05, yA = area - sA.height - area * 0.04
    let xB = W - sB.width - W * 0.05, yB = area * 0.10
    placed(imgA, width: w, x: xA, y: yA, tilt: 3)
    placed(imgB, width: w, x: xB, y: yB, tilt: -3)
    pill(labelA, x: xA + sA.width * 0.04, centerY: yA - labelRow * 0.55, align: .left)
    pill(labelB, x: xB + sB.width - sB.width * 0.04, centerY: yB - labelRow * 0.55, align: .right)

case "mixed":
    // Landscape A at the left, portrait B in front at the right.
    let hB = area * 0.86
    let wB = hB * aspect(imgB)
    let sB = padSize(imgB, width: wB)
    let wA = W * 0.66
    let sA = padSize(imgA, width: wA)
    let xA = W * 0.04, yA = (area - sA.height) / 2 + area * 0.06
    let xB = W - sB.width - W * 0.05, yB = (area - sB.height) / 2 - area * 0.01
    placed(imgA, width: wA, x: xA, y: yA)
    placed(imgB, width: wB, x: xB, y: yB)
    pill(labelA, x: xA + unit * 0.01, centerY: yA - labelRow * 0.55, align: .left)
    pill(labelB, x: xB + sB.width / 2, centerY: yB - labelRow * 0.5 + unit * 0.004, align: .center)

case "duo":
    let gapX = W * 0.035
    let w = (W - 3 * gapX) / 2
    let sA = padSize(imgA, width: w), sB = padSize(imgB, width: w)
    let y = (area - max(sA.height, sB.height) - labelRow) / 2 + labelRow
    placed(imgA, width: w, x: gapX, y: y, tilt: 1.5)
    placed(imgB, width: w, x: 2 * gapX + w, y: y, tilt: -1.5)
    pill(labelA, x: gapX + w / 2, centerY: y - labelRow * 0.6, align: .center)
    pill(labelB, x: 2 * gapX + w * 1.5, centerY: y - labelRow * 0.6, align: .center)

default: // stack
    var w = W * 0.92
    let gap = labelRow * 1.15
    let total = { padSize(imgA, width: w).height + padSize(imgB, width: w).height + 2 * gap }
    if total() > area * 0.99 { w *= area * 0.99 / total() }
    let sA = padSize(imgA, width: w), sB = padSize(imgB, width: w)
    let x = (W - w) / 2
    let top = area - (area - total()) / 2
    let yA = top - sA.height
    let yB = yA - gap - sB.height
    placed(imgA, width: w, x: x, y: yA)
    placed(imgB, width: w, x: x, y: yB)
    pill(labelA, x: W / 2, centerY: yA - gap / 2, align: .center)
    pill(labelB, x: W / 2, centerY: yB - gap / 2, align: .center)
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
