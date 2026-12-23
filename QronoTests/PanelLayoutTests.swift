import Foundation
import Testing
@testable import Qrono

struct PanelLayoutTests {
    let window = CGSize(width: 1280, height: 760)

    func layout(_ open: Set<Panel>) -> PanelLayout {
        var layout = PanelLayout()
        layout.open = open
        return layout
    }

    @Test func closedPanelsTakeNoSpace() {
        #expect(layout([]).frames(in: window) == PanelLayout.Frames())
    }

    @Test func bottomPanelsShareOneArea() {
        let both = layout([.git, .terminal]).frames(in: window)
        #expect(both.git + both.terminal == 1280)
        #expect(both.git > 0 && both.terminal > 0)
        #expect(layout([.git]).frames(in: window).git == 1280)
        #expect(layout([.terminal]).frames(in: window).terminal == 1280)
    }

    @Test func smallWindowsKeepTheCenterUsable() {
        var wide = layout(Set(Panel.allCases))
        (wide.projectWidth, wide.aiWidth, wide.bottomHeight) = (560, 560, 900)
        let f = wide.frames(in: Size.minWindow)
        #expect(Size.minWindow.width - f.project - f.ai >= PanelLayout.minCenterWidth - 0.001)
        #expect(f.project >= PanelLayout.sideRange.lowerBound && f.ai >= PanelLayout.sideRange.lowerBound)
        #expect(Size.minWindow.height - f.bottom >= PanelLayout.minCenterHeight)
        // The stored sizes come back in a larger window.
        #expect(wide.frames(in: CGSize(width: 2000, height: 1200)).project == 560)
    }

    @Test func dividersFollowThePointer() {
        let all = layout(Set(Panel.allCases))
        #expect(all.moving(.project, by: 40, in: window).projectWidth == all.projectWidth + 40)
        #expect(all.moving(.ai, by: 40, in: window).aiWidth == all.aiWidth - 40)
        #expect(all.moving(.bottom, by: -40, in: window).bottomHeight == all.bottomHeight + 40)
        let before = all.frames(in: window).git
        let after = all.moving(.gitTerminal, by: 30, in: window).frames(in: window).git
        #expect(abs(after - before - 30) < 0.001)
    }

    @Test func dividersStopAtTheLimits() {
        let all = layout(Set(Panel.allCases))
        for delta in [-5000.0, 5000] {
            for divider in [PanelLayout.Divider.project, .ai, .bottom, .gitTerminal] {
                let f = all.moving(divider, by: delta, in: window).frames(in: window)
                #expect(1280 - f.project - f.ai >= PanelLayout.minCenterWidth - 0.001)
                #expect(f.project >= 180 && f.ai >= 180 && f.bottom >= 120 && 760 - f.bottom >= 160)
            }
        }
    }

    @Test func resettingRestoresOneDivider() {
        var changed = PanelLayout()
        (changed.projectWidth, changed.aiWidth) = (400, 500)
        let reset = changed.resetting(.project)
        #expect(reset.projectWidth == PanelLayout().projectWidth && reset.aiWidth == 500)
    }
}
