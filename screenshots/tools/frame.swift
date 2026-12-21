// Usage: swift frame.swift <input.png> <output.png> <caption> [width height]
// Draws the screenshot scaled down, with rounded corners, under a caption,
// on a solid background, at the input's pixel size or at width × height
// (e.g. 1206 2622 for the iPhone 6.3" slot in App Store Connect).
import AppKit

let args = CommandLine.arguments
guard args.count == 4 || args.count == 6, let src = NSImage(contentsOfFile: args[1]),
      let rep = src.representations.first else {
    fatalError("usage: frame in.png out.png caption")
}
let W = args.count == 6 ? CGFloat(Double(args[4])!) : CGFloat(rep.pixelsWide)
let H = args.count == 6 ? CGFloat(Double(args[5])!) : CGFloat(rep.pixelsHigh)
let caption = args[3]
let landscape = W > H

let out = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: out)
NSGraphicsContext.current!.imageInterpolation = .high

// Background: deep green, the colour of a leaf.
NSColor(srgbRed: 0.12, green: 0.30, blue: 0.22, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: W, height: H).fill()

// Caption at the top.
let captionHeight = H * (landscape ? 0.17 : 0.16)
let fontSize = landscape ? H * 0.052 : W * 0.072
let para = NSMutableParagraphStyle()
para.alignment = .center
para.lineBreakMode = .byWordWrapping
let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: fontSize, weight: .bold),
    .foregroundColor: NSColor.white,
    .paragraphStyle: para,
]
let text = NSAttributedString(string: caption, attributes: attrs)
let textWidth = W * 0.86
let bounds = text.boundingRect(with: NSSize(width: textWidth, height: captionHeight),
                               options: [.usesLineFragmentOrigin])
let textRect = NSRect(x: (W - textWidth) / 2,
                      y: H - captionHeight + (captionHeight - bounds.height) / 2 - H * 0.005,
                      width: textWidth, height: bounds.height)
text.draw(with: textRect, options: [.usesLineFragmentOrigin])

// Screenshot below, scaled to fit, rounded corners.
let margin = H * 0.03
let availH = H - captionHeight - margin
let scale = min(availH / H, (W - 2 * margin) / W)
let sw = W * scale, sh = H * scale
let shotRect = NSRect(x: (W - sw) / 2, y: margin, width: sw, height: sh)
let radius = min(sw, sh) * 0.045
NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
shadow.shadowBlurRadius = W * 0.015
shadow.shadowOffset = NSSize(width: 0, height: -W * 0.004)
shadow.set()
NSColor.white.setFill()
NSBezierPath(roundedRect: shotRect, xRadius: radius, yRadius: radius).fill()
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: shotRect, xRadius: radius, yRadius: radius).addClip()
src.draw(in: shotRect, from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.restoreGraphicsState()
// App Store Connect rejects images with an alpha channel: flatten to RGB.
let cg = out.cgImage!
let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
let flat = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! flat.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[2]))
