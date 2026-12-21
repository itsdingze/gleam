import AppKit

enum MenuBarStatusImage {
    private static let iconSide: CGFloat = 15
    private static let dotDiameter: CGFloat = 6
    private static let updateBadgeDiameter: CGFloat = 9
    private static let ringWidth: CGFloat = 1.25
    private static let dotOverhang: CGFloat = 1.5

    static func make(isOn: Bool, hasUpdate: Bool) -> NSImage {
        let glyph = NSImage(resource: isOn ? .menuBarCameraOn : .menuBarCameraOff)
        let canvas = NSSize(width: iconSide + dotOverhang, height: iconSide + dotOverhang)
        let image = NSImage(size: canvas, flipped: true) { _ in
            drawGlyph(glyph)
            if hasUpdate {
                let badgeRect = cornerRect(diameter: updateBadgeDiameter)
                cutRing(around: badgeRect)
                drawUpdateBadge(in: badgeRect)
            } else {
                let dotRect = cornerRect(diameter: dotDiameter)
                cutRing(around: dotRect)
                drawDot(color: isOn ? .systemGreen : .systemRed, in: dotRect)
            }
            return true
        }
        image.isTemplate = false
        return image
    }

    private static func cornerRect(diameter: CGFloat) -> NSRect {
        let origin = iconSide + dotOverhang - diameter
        return NSRect(x: origin, y: origin, width: diameter, height: diameter)
    }

    private static func drawGlyph(_ glyph: NSImage) {
        let glyphRect = NSRect(x: 0, y: 0, width: iconSide, height: iconSide)
        glyph.draw(in: glyphRect)
        NSColor.labelColor.set()
        glyphRect.fill(using: .sourceAtop)
    }

    private static func cutRing(around rect: NSRect) {
        NSColor.black.setFill()
        NSGraphicsContext.current?.compositingOperation = .destinationOut
        NSBezierPath(ovalIn: rect.insetBy(dx: -ringWidth, dy: -ringWidth)).fill()
        NSGraphicsContext.current?.compositingOperation = .sourceOver
    }

    private static func drawDot(color: NSColor, in rect: NSRect) {
        color.setFill()
        NSBezierPath(ovalIn: rect).fill()
    }

    private static func drawUpdateBadge(in rect: NSRect) {
        NSImage(systemSymbolName: "arrow.down.circle.fill", accessibilityDescription: nil)?
            .withSymbolConfiguration(.preferringMonochrome())?
            .draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        NSColor.labelColor.setFill()
        NSGraphicsContext.current?.compositingOperation = .sourceAtop
        NSBezierPath(ovalIn: rect).fill()
        NSGraphicsContext.current?.compositingOperation = .sourceOver
    }
}
