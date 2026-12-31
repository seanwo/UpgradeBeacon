import AppKit

let marketing = URL(fileURLWithPath: "demo/marketing", isDirectory: true)
let iconSet = URL(fileURLWithPath: ".build/UpgradeBeacon.iconset", isDirectory: true)
guard let logo = NSImage(contentsOf: marketing.appending(path: "upgradebeacon.svg")) else {
    fatalError("Cannot load the UpgradeBeacon logo")
}

func render(pixels: Int, background: NSColor? = nil) throws -> Data {
    guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
        throw CocoaError(.fileWriteUnknown)
    }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    let bounds = NSRect(x: 0, y: 0, width: pixels, height: pixels)
    if let background {
        background.setFill()
        // Small Finder icons need rounded corners in the source artwork.
        if pixels <= 64 {
            let radius = bounds.width * 0.225
            NSBezierPath(roundedRect: bounds, xRadius: radius, yRadius: radius).fill()
        } else {
            bounds.fill()
        }
    }
    let inset = background == nil ? 0 : bounds.width * 0.10
    logo.draw(in: bounds.insetBy(dx: inset, dy: inset))
    guard let png = bitmap.representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    return png
}

if CommandLine.arguments.contains("--marketing") {
    try render(pixels: 1024).write(to: marketing.appending(path: "upgradebeacon.png"))
}

let navy = NSColor(srgbRed: 17/255, green: 47/255, blue: 59/255, alpha: 1)
try FileManager.default.createDirectory(at: iconSet, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 1 ? "" : "@2x"
        let name = "icon_\(size)x\(size)\(suffix).png"
        let png = try render(pixels: size * scale, background: navy)
        try png.write(to: iconSet.appending(path: name))
    }
}
