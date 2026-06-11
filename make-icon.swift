// Renders the StayAwake app icon as a 1024x1024 PNG.
// Usage: swift make-icon.swift [output.png]
import AppKit

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "build/icon_1024.png"
let canvas: CGFloat = 1024

// macOS Big Sur+ icon grid: 824x824 squircle centered in a 1024 canvas.
let squircleRect = NSRect(x: 100, y: 100, width: 824, height: 824)
let cornerRadius: CGFloat = 185

func tinted(_ image: NSImage, _ color: NSColor) -> NSImage {
    let result = NSImage(size: image.size)
    result.lockFocus()
    image.draw(at: .zero, from: .zero, operation: .sourceOver, fraction: 1)
    color.set()
    NSRect(origin: .zero, size: image.size).fill(using: .sourceAtop)
    result.unlockFocus()
    return result
}

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(canvas), pixelsHigh: Int(canvas),
    bitsPerSample: 8, samplesPerPixel: 4,
    hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0
) else {
    fatalError("Could not create bitmap")
}
rep.size = NSSize(width: canvas, height: canvas)

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// Night-sky background, lighter at the top.
let squircle = NSBezierPath(roundedRect: squircleRect, xRadius: cornerRadius, yRadius: cornerRadius)
NSGradient(
    starting: NSColor(red: 0.16, green: 0.19, blue: 0.45, alpha: 1),
    ending: NSColor(red: 0.04, green: 0.04, blue: 0.16, alpha: 1)
)!.draw(in: squircle, angle: -90)

NSGraphicsContext.current?.saveGraphicsState()
squircle.addClip()

// A few stars, kept clear of the sun in the middle.
let stars: [(x: CGFloat, y: CGFloat, r: CGFloat, a: CGFloat)] = [
    (250, 780, 9, 0.9), (770, 800, 6, 0.7), (850, 620, 4, 0.6),
    (180, 560, 5, 0.7), (230, 280, 6, 0.8), (750, 250, 8, 0.9),
    (520, 860, 4, 0.6), (470, 165, 5, 0.7),
]
for star in stars {
    NSColor(white: 1, alpha: star.a).setFill()
    NSBezierPath(ovalIn: NSRect(x: star.x - star.r, y: star.y - star.r,
                                width: star.r * 2, height: star.r * 2)).fill()
}

// Glowing sun in the center.
let config = NSImage.SymbolConfiguration(pointSize: 500, weight: .medium)
guard let sun = NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil)?
    .withSymbolConfiguration(config) else {
    fatalError("Could not load sun.max.fill symbol")
}
let tintedSun = tinted(sun, NSColor(red: 1.0, green: 0.82, blue: 0.3, alpha: 1))

let sunWidth: CGFloat = 540
let sunHeight = sunWidth * sun.size.height / sun.size.width
let sunRect = NSRect(x: (canvas - sunWidth) / 2, y: (canvas - sunHeight) / 2,
                     width: sunWidth, height: sunHeight)

let glow = NSShadow()
glow.shadowColor = NSColor(red: 1.0, green: 0.75, blue: 0.3, alpha: 0.8)
glow.shadowBlurRadius = 60
glow.set()
tintedSun.draw(in: sunRect, from: .zero, operation: .sourceOver, fraction: 1)

NSGraphicsContext.current?.restoreGraphicsState()
NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not encode PNG")
}
try png.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath)")
