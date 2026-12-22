// Usage: swift banners.swift <output folder> [--guides]
// The App Store header (3840 × 1646) and search results (3840 × 2560) images:
// the three reading modes as pages, joined up as the layers of a neural
// network, in the app icon's colours. Everything that matters stays inside
// Apple's art safe area; --guides draws that area for checking.
// https://developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications
import AppKit

let folder = CommandLine.arguments[1]
let guides = CommandLine.arguments.contains("--guides")

func rgb(_ hex: Int, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: a)
}
let navy = rgb(0x17305A), night = rgb(0x0B1627), cream = rgb(0xF6F0E6), grey = rgb(0xAEB8C8), orange = rgb(0xFF6B22)

struct Layout {
    let name: String, size: CGSize, safe: CGRect
    let card: CGSize, gap: CGFloat, label: CGFloat, labelGap: CGFloat
}
let layouts = [
    Layout(name: "header", size: CGSize(width: 3840, height: 1646), safe: CGRect(x: 1097, y: 493, width: 1646, height: 661),
           card: CGSize(width: 426, height: 526), gap: 160, label: 64, labelGap: 40),
    Layout(name: "search-results", size: CGSize(width: 3840, height: 2560), safe: CGRect(x: 836, y: 765, width: 2168, height: 1030),
           card: CGSize(width: 564, height: 830), gap: 204, label: 92, labelGap: 60),
]

func line(_ a: CGPoint, _ b: CGPoint, _ w: CGFloat, _ c: NSColor) {
    let p = NSBezierPath(); p.move(to: a); p.line(to: b); p.lineWidth = w; c.setStroke(); p.stroke()
}
func dot(_ c: CGPoint, _ r: CGFloat, _ color: NSColor) {
    color.setFill(); NSBezierPath(ovalIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)).fill()
}
func bar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: NSColor) {
    c.setFill(); NSBezierPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), xRadius: min(w, h) / 2, yRadius: min(w, h) / 2).fill()
}
func text(_ s: String, _ font: NSFont, _ c: NSColor, center: CGPoint) {
    let t = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: c])
    let z = t.size()
    t.draw(at: CGPoint(x: center.x - z.width / 2, y: center.y - z.height / 2))
}
func serif(_ size: CGFloat) -> NSFont {
    let base = NSFont.systemFont(ofSize: size, weight: .bold)
    return NSFont(descriptor: base.fontDescriptor.withDesign(.serif)!, size: size)!
}

func render(_ l: Layout) {
    let W = l.size.width, H = l.size.height
    // No alpha channel: Apple refuses images that have one.
    let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    ctx.translateBy(x: 0, y: H); ctx.scaleBy(x: 1, y: -1)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
    NSGradient(starting: navy, ending: night)!.draw(in: CGRect(x: 0, y: 0, width: W, height: H), angle: 90)

    let u = l.card.width / 584
    let top = l.safe.minY + (l.safe.height - l.card.height - l.labelGap - l.label) / 2
    let left = l.safe.midX - (3 * l.card.width + 2 * l.gap) / 2
    let cards = (0..<3).map { CGRect(x: left + CGFloat($0) * (l.card.width + l.gap), y: top, width: l.card.width, height: l.card.height) }

    // The network. Each side of a page is a layer; more layers run out to the
    // edges of the image, taller and fainter the further they are.
    func layer(_ x: CGFloat, _ n: Int, _ height: CGFloat) -> [CGPoint] {
        (0..<n).map { CGPoint(x: x, y: cards[0].midY + (CGFloat($0) - CGFloat(n - 1) / 2) * height / CGFloat(n - 1)) }
    }
    func connect(_ a: [CGPoint], _ b: [CGPoint], _ alpha: CGFloat, _ w: CGFloat) {
        for p in a { for q in b { line(p, q, w, orange.withAlphaComponent(alpha)) } }
    }
    let inner = l.card.height * 0.74
    // The layer that spans the image: the last one that still fits on it.
    let reach: CGFloat = l.safe.minX > 1000 ? 4 : 3
    let edges = cards.map { (layer($0.minX, 4, inner), layer($0.maxX, 4, inner)) }
    var outer: [(layer: [CGPoint], alpha: CGFloat)] = []
    for side in [-1.0, 1.0] as [CGFloat] {
        var previous = side < 0 ? edges[0].0 : edges[2].1
        var x = previous[0].x
        for (i, n) in [5, 7, 6, 8, 7].enumerated() {
            x += side * (l.gap * 1.35 + CGFloat(i) * 34 * u)
            let next = layer(x, n, l.card.height + (H * 0.94 - l.card.height) * CGFloat(i + 1) / reach)
            let alpha = 0.62 * pow(0.66, CGFloat(i))
            connect(previous, next, alpha * 0.62, 5 * u)
            outer.append((next, alpha)); previous = next
        }
    }
    connect(edges[0].1, edges[1].0, 0.85, 6 * u)
    connect(edges[1].1, edges[2].0, 0.85, 6 * u)
    for o in outer { for p in o.layer { dot(p, 21 * u, night); dot(p, 19 * u, orange.withAlphaComponent(min(1, o.alpha + 0.2))) } }

    // Pages.
    for c in cards {
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -26 * u), blur: 60 * u, color: NSColor.black.withAlphaComponent(0.45).cgColor)
        cream.setFill(); NSBezierPath(roundedRect: c, xRadius: 44 * u, yRadius: 44 * u).fill()
        ctx.restoreGState()
    }
    for e in edges { for p in e.0 + e.1 { dot(p, 28 * u, night); dot(p, 23 * u, orange) } }

    let pad = 62 * u, bh = 26 * u
    // 1. Two books: the same law in two languages, the same line marked.
    do {
        let c = cards[0], half = c.width / 2
        NSGradient(colors: [rgb(0xC9BDA8, 0), rgb(0xC9BDA8, 0.9), rgb(0xC9BDA8, 0)])!
            .draw(in: CGRect(x: c.midX - 26 * u, y: c.minY, width: 52 * u, height: c.height), angle: 0)
        let step = (c.height - 265 * u) / 6
        for (k, title) in ["Law I", "Lex I"].enumerated() {
            let x = c.minX + CGFloat(k) * half + (k == 0 ? 54 : 40) * u, w = half - 94 * u
            text(title, serif(80 * u), navy, center: CGPoint(x: x + w / 2, y: c.minY + 112 * u))
            for i in 0..<6 {
                let short: CGFloat = i == 5 ? 0.6 : 1
                bar(x, c.minY + 205 * u + CGFloat(i) * step, w * short, bh, i == 2 ? orange : grey)
            }
        }
    }
    // 2. RSVP: one word large, and marked in its line above.
    do {
        let c = cards[1], w = c.width - 2 * pad, y = c.minY + 80 * u
        bar(c.minX + pad, y, w, bh, grey)
        bar(c.minX + pad, y + 58 * u, w * 0.34, bh, grey)
        bar(c.minX + pad + w * 0.40, y + 58 * u, w * 0.26, bh, orange)
        bar(c.minX + pad + w * 0.72, y + 58 * u, w * 0.28, bh, grey)
        bar(c.minX + pad, y + 116 * u, w * 0.7, bh, grey)
        let bottom = c.maxY - 105 * u
        text("motion", .systemFont(ofSize: 134 * u, weight: .heavy), night, center: CGPoint(x: c.midX, y: (y + 142 * u + bottom - 52 * u) / 2))
        navy.setFill()
        let p = NSBezierPath(); let r = 40 * u
        p.move(to: CGPoint(x: c.midX - r * 0.75, y: bottom - r)); p.line(to: CGPoint(x: c.midX + r, y: bottom)); p.line(to: CGPoint(x: c.midX - r * 0.75, y: bottom + r)); p.close(); p.fill()
        for s in [-1.0, 1.0] as [CGFloat] {
            let x = c.midX + s * 150 * u, t = 25 * u
            let q = NSBezierPath(); q.move(to: CGPoint(x: x + s * t, y: bottom)); q.line(to: CGPoint(x: x - s * t * 0.7, y: bottom - t)); q.line(to: CGPoint(x: x - s * t * 0.7, y: bottom + t)); q.close()
            grey.setFill(); q.fill(); bar(x - s * t * 1.35 - 5 * u, bottom - t, 10 * u, 2 * t, grey)
        }
    }
    // 3. Read aloud: the spoken sentence marked, and its sound.
    do {
        let c = cards[2], w = c.width - 2 * pad, y = c.minY + 80 * u
        let rows: [(CGFloat, NSColor)] = [(1, grey), (1, orange), (0.62, orange), (0.85, grey)]
        for (i, r) in rows.enumerated() { bar(c.minX + pad, y + CGFloat(i) * 58 * u, w * r.0, bh, r.1) }
        let from = y + 4 * 58 * u, mid = (from + c.maxY - 50 * u) / 2, tall = min(c.maxY - 60 * u - from, 330 * u)
        let wave: [CGFloat] = [0.22, 0.45, 0.8, 0.5, 1, 0.68, 0.9, 0.42, 0.62, 0.3, 0.18]
        let bw = 24 * u, pitch = (w - bw) / CGFloat(wave.count - 1)
        for (i, v) in wave.enumerated() {
            let h = max(bw, tall * v)
            orange.setFill()
            NSBezierPath(roundedRect: CGRect(x: c.minX + pad + CGFloat(i) * pitch, y: mid - h / 2, width: bw, height: h), xRadius: bw / 2, yRadius: bw / 2).fill()
        }
    }
    for (c, s) in zip(cards, ["Side by side", "Word by word", "Read aloud"]) {
        text(s, .systemFont(ofSize: l.label, weight: .bold), cream, center: CGPoint(x: c.midX, y: c.maxY + l.labelGap + l.label / 2))
    }
    if guides { NSColor.green.setStroke(); let p = NSBezierPath(rect: l.safe); p.lineWidth = 6; p.stroke() }

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(folder)/\(l.name)\(guides ? "-guides" : "").png"))
}
layouts.forEach(render)
