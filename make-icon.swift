// Draws AppIcon.icns: tomato-red rounded square with a white timer ring. Run: swift make-icon.swift
import AppKit
func png(_ size: Int, _ path: String) {
    let s = CGFloat(size)
    let img = NSImage(size: NSSize(width: s, height: s), flipped: false) { _ in
        let inset = s * 0.1, r = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
        NSGradient(starting: NSColor(red: 1, green: 0.42, blue: 0.35, alpha: 1),
                   ending: NSColor(red: 0.85, green: 0.15, blue: 0.2, alpha: 1))!
            .draw(in: NSBezierPath(roundedRect: r, xRadius: r.width * 0.225, yRadius: r.width * 0.225), angle: -90)
        let c = NSPoint(x: s / 2, y: s / 2), rad = r.width * 0.3, lw = r.width * 0.07
        let track = NSBezierPath(); track.appendArc(withCenter: c, radius: rad, startAngle: 0, endAngle: 360)
        track.lineWidth = lw; NSColor(white: 1, alpha: 0.3).setStroke(); track.stroke()
        let arc = NSBezierPath(); arc.appendArc(withCenter: c, radius: rad, startAngle: 90, endAngle: -150, clockwise: true)
        arc.lineWidth = lw; arc.lineCapStyle = .round; NSColor.white.setStroke(); arc.stroke()
        let dot = rad * 0.18
        NSColor.white.setFill(); NSBezierPath(ovalIn: NSRect(x: c.x - dot, y: c.y - dot, width: 2 * dot, height: 2 * dot)).fill()
        return true
    }
    let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
let dir = "AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
for b in [16, 32, 128, 256, 512] { png(b, "\(dir)/icon_\(b)x\(b).png"); png(b * 2, "\(dir)/icon_\(b)x\(b)@2x.png") }
