import AppKit
import Testing
@testable import Gleam

struct MirrorPanelTests {
    private let panel = MirrorPanel(
        contentRect: CGRect(x: 0, y: 0, width: 388, height: 360)
    )

    @Test func panelIsBorderlessAndClickThroughChrome() {
        #expect(panel.isOpaque == false)
        #expect(panel.backgroundColor == .clear)
        #expect(panel.hasShadow == false)
        #expect(panel.isMovable == false)
        #expect(panel.styleMask.contains(.borderless))
        #expect(panel.styleMask.contains(.nonactivatingPanel))
    }

    @Test func panelKeepsTheSizeItWasGiven() {
        #expect(panel.frame.width == 388)
        #expect(panel.frame.height == 360)
    }

    @Test func panelStaysOverTheMenuBarAtEveryLevel() throws {
        let screen = try #require(NSScreen.screens.first)
        let frame = CGRect(x: screen.frame.midX - 200, y: screen.frame.maxY - 400, width: 400, height: 400)
        let panel = MirrorPanel(contentRect: frame)
        panel.level = .floating

        #expect(panel.constrainFrameRect(frame, to: screen) == frame)
    }

    @Test func panelRefusesKeyStatusUnlessOnboardingAsksForIt() {
        #expect(panel.canBecomeKey == false)

        panel.acceptsKey = true
        #expect(panel.canBecomeKey)

        panel.acceptsKey = false
        #expect(panel.canBecomeKey == false)
    }
}
