// Draws docs/banner.jpg (1280x640, also fits GitHub's social preview).
// Run: swift make-banner.swift [screenshot.png]
import AppKit
let W: CGFloat = 1280, H: CGFloat = 640
let shot = CommandLine.arguments.dropFirst().first.flatMap { NSImage(contentsOfFile: $0) }
let img = NSImage(size: NSSize(width: W, height: H), flipped: false) { _ in
    NSGradient(colors: [NSColor(red: 0.10, green: 0.06, blue: 0.16, alpha: 1),
                        NSColor(red: 0.05, green: 0.12, blue: 0.14, alpha: 1)])!
        .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -30)
    // soft glow behind the content
    for (c, x, y, r) in [(NSColor.systemRed, 240.0, 380.0, 420.0), (NSColor.systemTeal, 1000.0, 260.0, 460.0)] {
        let p = NSPoint(x: x, y: y)
        NSGradient(starting: c.withAlphaComponent(0.22), ending: c.withAlphaComponent(0))!
            .draw(fromCenter: p, radius: 0, toCenter: p, radius: r, options: [])
    }
    let textX: CGFloat = shot == nil ? 0 : 90
    let align: NSTextAlignment = shot == nil ? .center : .left
    let para = NSMutableParagraphStyle(); para.alignment = align
    let colW: CGFloat = shot == nil ? W : 560
    if let icon = NSImage(contentsOfFile: "AppIcon.icns") {
        let s: CGFloat = 150
        icon.draw(in: NSRect(x: shot == nil ? (W - s) / 2 : textX - 14, y: 405, width: s, height: s))
    }
    func text(_ t: String, top: CGFloat, _ font: NSFont, _ color: NSColor) { // top = y of the text's top edge
        let a = NSAttributedString(string: t, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: para])
        let h = a.boundingRect(with: NSSize(width: colW, height: 1000), options: .usesLineFragmentOrigin).height
        a.draw(in: NSRect(x: textX, y: top - h, width: colW, height: h))
    }
    text("Pomodoro", top: 395, .systemFont(ofSize: 76, weight: .bold), .white)
    text("A tiny focus timer that floats\nabove your work.", top: 290, .systemFont(ofSize: 30, weight: .regular), NSColor(white: 1, alpha: 0.78))
    text("Liquid Glass  ·  Menu bar  ·  macOS 26  ·  ~500 KB", top: 185, .systemFont(ofSize: 20, weight: .semibold), NSColor(white: 1, alpha: 0.5))
    if let shot {
        let maxW: CGFloat = 560, maxH: CGFloat = 520
        let k = min(maxW / shot.size.width, maxH / shot.size.height)
        let r = NSRect(x: W - 70 - shot.size.width * k, y: (H - shot.size.height * k) / 2,
                       width: shot.size.width * k, height: shot.size.height * k)
        NSGraphicsContext.saveGraphicsState()
        let sh = NSShadow(); sh.shadowBlurRadius = 40; sh.shadowColor = .black.withAlphaComponent(0.6); sh.shadowOffset = NSSize(width: 0, height: -12); sh.set()
        NSColor.black.setFill(); NSBezierPath(roundedRect: r, xRadius: 20, yRadius: 20).fill() // casts the shadow
        NSGraphicsContext.restoreGraphicsState()
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(roundedRect: r, xRadius: 20, yRadius: 20).addClip()
        shot.draw(in: r)
        NSGraphicsContext.restoreGraphicsState()
    }
    return true
}
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
img.draw(in: NSRect(x: 0, y: 0, width: W, height: H))
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.85])!.write(to: URL(fileURLWithPath: "docs/banner.jpg"))
print("wrote docs/banner.jpg")
