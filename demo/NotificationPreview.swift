import AppKit

/// Draw the example offscreen so README generation never posts an actual alert.
@MainActor
enum NotificationPreview {
    static func render(_ notification: ReleaseNotification, scale: CGFloat) throws {
        guard let icon = NSImage(contentsOfFile: "AppIcon.png") else {
            throw CocoaError(.fileReadCorruptFile)
        }
        for dark in [false, true] {
            let png = try banner(notification, icon: icon, dark: dark, scale: scale)
            let filename = dark ? "notification.dark.png" : "notification.png"
            try png.write(to: URL(fileURLWithPath: filename))
        }
    }

    private static func banner(_ notification: ReleaseNotification, icon: NSImage,
                               dark: Bool, scale: CGFloat) throws -> Data {
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(360 * scale),
            pixelsHigh: Int(80 * scale), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
            isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
            let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
            throw CocoaError(.fileWriteUnknown)
        }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = context
        context.cgContext.scaleBy(x: scale, y: scale)
        drawBackground(dark: dark)
        drawIcon(icon)
        let color = NSColor(white: dark ? 0.98 : 0.08, alpha: 1)
        for (text, y, weight) in [(notification.title, 42, NSFont.Weight.semibold),
                                  (notification.body, 25, .regular)] {
            (text as NSString).draw(at: NSPoint(x: 66, y: y), withAttributes: [
                .font: NSFont.systemFont(ofSize: 13, weight: weight), .foregroundColor: color
            ])
        }
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return png
    }

    private static func drawIcon(_ icon: NSImage) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        let rect = NSRect(x: 22, y: 25, width: 32, height: 32)
        NSBezierPath(roundedRect: rect, xRadius: 7, yRadius: 7).addClip()
        icon.draw(in: rect)
    }

    private static func drawBackground(dark: Bool) {
        let bounds = NSRect(x: 8, y: 10, width: 344, height: 62)
        let box = NSBezierPath(roundedRect: bounds, xRadius: 20, yRadius: 20)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowBlurRadius = 5
        shadow.shadowOffset = NSSize(width: 0, height: -2)
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.18)
        shadow.set()
        NSColor(white: dark ? 0.17 : 0.96, alpha: 1).setFill()
        box.fill()
        NSGraphicsContext.restoreGraphicsState()

        let palette = dark ? [0x302938, 0x26394b, 0x253448, 0x3e3047] : [0xf5f2fa, 0xe6f0f9, 0xeaf3f9, 0xf6eef9]
        let colors = palette.map { rgb in
            NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                    blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }
        NSGradient(colors: colors)?.draw(in: box, angle: 12)
        NSColor(white: dark ? 1 : 0, alpha: 0.19).setStroke()
        box.lineWidth = 0.65
        box.stroke()
    }
}
