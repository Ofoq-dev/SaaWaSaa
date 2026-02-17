#!/usr/bin/env swift

import AppKit

// MARK: - Configuration

let gradientColors = [
    NSColor(red: 0.10, green: 0.05, blue: 0.30, alpha: 1.0), // top - purple
    NSColor(red: 0.05, green: 0.05, blue: 0.20, alpha: 1.0), // middle - dark blue
    NSColor(red: 0.00, green: 0.15, blue: 0.25, alpha: 1.0), // bottom - teal blue
]

let iconSizes: [(name: String, size: Int)] = [
    ("icon_16x16",      16),
    ("icon_16x16@2x",   32),
    ("icon_32x32",      32),
    ("icon_32x32@2x",   64),
    ("icon_128x128",    128),
    ("icon_128x128@2x", 256),
    ("icon_256x256",    256),
    ("icon_256x256@2x", 512),
    ("icon_512x512",    512),
    ("icon_512x512@2x", 1024),
]

let scriptDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let projectDir = scriptDir.deletingLastPathComponent()
let iconsetDir = projectDir.appendingPathComponent("AppIcon.iconset")
let icnsOutput = projectDir.appendingPathComponent("Sources/SaaWaSaa/Resources/AppIcon.icns")

// MARK: - Drawing

func tintedSymbol(name: String, pointSize: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSImage? {
    guard let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil) else { return nil }
    let config = NSImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
    guard let configured = symbol.withSymbolConfiguration(config) else { return nil }

    let symbolSize = configured.size
    let tinted = NSImage(size: symbolSize)
    tinted.lockFocus()
    configured.draw(in: NSRect(origin: .zero, size: symbolSize))
    color.setFill()
    NSRect(origin: .zero, size: symbolSize).fill(using: .sourceAtop)
    tinted.unlockFocus()
    return tinted
}

func renderIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let image = NSImage(size: NSSize(width: s, height: s))

    image.lockFocus()
    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }

    // Rounded rect path (macOS icon shape ~18.5% corner radius)
    let cornerRadius = s * 0.185
    let rect = CGRect(x: 0, y: 0, width: s, height: s)
    let path = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    // Clip to rounded rect
    ctx.addPath(path)
    ctx.clip()

    // Draw gradient background
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let cgColors = gradientColors.map { $0.cgColor } as CFArray
    let locations: [CGFloat] = [0.0, 0.5, 1.0]

    if let gradient = CGGradient(colorsSpace: colorSpace, colors: cgColors, locations: locations) {
        ctx.drawLinearGradient(
            gradient,
            start: CGPoint(x: 0, y: s),
            end: CGPoint(x: s, y: 0),
            options: []
        )
    }

    // Draw subtle inner glow
    ctx.saveGState()
    ctx.addPath(path)
    ctx.setShadow(offset: CGSize(width: 0, height: 0), blur: s * 0.08, color: NSColor(white: 1.0, alpha: 0.08).cgColor)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.1).cgColor)
    ctx.setLineWidth(s * 0.01)
    ctx.strokePath()
    ctx.restoreGState()

    // Draw cup symbol (tinted white in isolated image, then composited with shadow)
    if let cup = tintedSymbol(name: "cup.and.saucer.fill", pointSize: s * 0.44, weight: .regular, color: .white) {
        let cupW = cup.size.width
        let cupH = cup.size.height
        let cupRect = CGRect(
            x: (s - cupW) / 2,
            y: (s - cupH) / 2 - s * 0.04,
            width: cupW,
            height: cupH
        )

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.015), blur: s * 0.04, color: NSColor(white: 0, alpha: 0.3).cgColor)
        cup.draw(in: cupRect, from: .zero, operation: .sourceOver, fraction: 1.0)
        ctx.restoreGState()
    }

    // Draw clock badge
    if let clock = tintedSymbol(name: "clock.fill", pointSize: s * 0.18, weight: .medium, color: .white) {
        let clockW = clock.size.width
        let clockH = clock.size.height

        let badgeCenterX = s * 0.74
        let badgeCenterY = s * 0.74

        // Badge background circle
        let circlePadding = max(clockW, clockH) * 0.35
        let circleSize = max(clockW, clockH) + circlePadding * 2
        let circleRect = CGRect(
            x: badgeCenterX - circleSize / 2,
            y: badgeCenterY - circleSize / 2,
            width: circleSize,
            height: circleSize
        )

        ctx.saveGState()
        ctx.setFillColor(NSColor(red: 0.2, green: 0.45, blue: 0.85, alpha: 1.0).cgColor)
        ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.01), blur: s * 0.025, color: NSColor(white: 0, alpha: 0.35).cgColor)
        ctx.fillEllipse(in: circleRect)
        ctx.restoreGState()

        // Clock symbol centered in the badge
        let clockRect = CGRect(
            x: badgeCenterX - clockW / 2,
            y: badgeCenterY - clockH / 2,
            width: clockW,
            height: clockH
        )
        clock.draw(in: clockRect, from: .zero, operation: .sourceOver, fraction: 1.0)
    }

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, to url: URL) {
    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else {
        print("Error: Failed to create PNG for \(url.lastPathComponent)")
        return
    }
    do {
        try pngData.write(to: url)
    } catch {
        print("Error writing \(url.lastPathComponent): \(error)")
    }
}

// MARK: - Main

// Create iconset directory
try? FileManager.default.removeItem(at: iconsetDir)
try FileManager.default.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

print("Generating icon PNGs...")
for entry in iconSizes {
    let image = renderIcon(size: entry.size)
    let url = iconsetDir.appendingPathComponent("\(entry.name).png")
    savePNG(image, to: url)
    print("  \(entry.name).png (\(entry.size)x\(entry.size))")
}

// Convert to .icns
print("Converting to .icns...")
let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["-c", "icns", iconsetDir.path, "-o", icnsOutput.path]

try process.run()
process.waitUntilExit()

if process.terminationStatus == 0 {
    print("Done: \(icnsOutput.path)")
    // Clean up iconset
    try? FileManager.default.removeItem(at: iconsetDir)
} else {
    print("Error: iconutil failed with status \(process.terminationStatus)")
    exit(1)
}
