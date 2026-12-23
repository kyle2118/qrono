import SwiftUI
import Testing
@testable import Qrono

struct ThemeTests {
    @Test func luminancePicksTheBases() {
        #expect(Theme.graphiteCobalt.darkBase == RGB(0x1E1E1C))
        #expect(Theme.graphiteCobalt.lightBase == RGB(0xD8CBB3))
        #expect(Theme.ember.darkBase == RGB(0x111111))
        for theme in Theme.allCases { #expect(theme.lightBase.luminance > theme.darkBase.luminance) }
    }

    @Test func contrastMatchesWCAG() {
        #expect(abs(RGB.white.contrast(with: .black) - 21) < 0.001)
        #expect(abs(RGB(0x777777).contrast(with: .white) - 4.48) < 0.01)
    }

    @Test(arguments: Theme.allCases, [true, false])
    func textIsReadable(theme: Theme, isDark: Bool) {
        let p = Palette(theme: theme, isDark: isDark)
        for surface in [p.workspace, p.panel, p.chrome, p.raised, p.hover, p.selection] {
            #expect(p.text.contrast(with: surface) >= 7)
            #expect(p.textSecondary.contrast(with: surface) >= 5.5)
            #expect(p.textTertiary.contrast(with: surface) >= 4.5)
            #expect(p.accentText.contrast(with: surface) >= 4.5)
            #expect(p.focus.contrast(with: surface) >= 3)
            for status in [p.success, p.warning, p.destructive] { #expect(status.contrast(with: surface) >= 4.5) }
        }
        #expect(p.onAccent.contrast(with: p.accent) >= 4.5)
        #expect((p.workspace.luminance < 0.5) == isDark)
    }
}
