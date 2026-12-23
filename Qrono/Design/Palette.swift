import SwiftUI

/// Semantic colors for one theme in one appearance. Views use these names and never raw colors.
struct Palette: Equatable, Sendable {
    let isDark: Bool

    // Backgrounds
    let workspace: RGB      // center area
    let panel: RGB          // side and bottom panels
    let chrome: RGB         // toolbar
    let raised: RGB         // cards, fields, buttons
    let hover: RGB
    let pressed: RGB
    let selection: RGB

    // Lines
    let border: RGB
    let borderStrong: RGB

    // Text
    let text: RGB
    let textSecondary: RGB
    let textTertiary: RGB
    let textDisabled: RGB

    // Accent: `accent` fills, `accentText` is for text and icons, `onAccent` sits on `accent`.
    let accent: RGB
    let accentText: RGB
    let onAccent: RGB
    let focus: RGB

    // Status
    let success: RGB
    let warning: RGB
    let destructive: RGB

    init(theme: Theme, isDark: Bool) {
        self.isDark = isDark
        let base = isDark ? theme.darkBase : theme.lightBase
        let ink = isDark ? theme.lightBase : theme.darkBase
        // Strongest legible color in this appearance; colors that need more contrast move toward it.
        let extreme = isDark ? RGB.white : RGB.black

        if isDark {
            workspace = base
            panel = base.mixed(with: ink, 0.035)
            chrome = base.mixed(with: ink, 0.06)
            raised = base.mixed(with: ink, 0.085)
        } else {
            // The panels carry the theme's own base; the workspace is a lighter tint of it.
            workspace = base.mixed(with: .white, 0.6)
            // A white base has no lighter tint, so there the panels take a little of the ink instead.
            let isWhite = base.luminance > 0.95
            panel = isWhite ? base.mixed(with: ink, 0.03) : base.mixed(with: .white, 0.3)
            chrome = isWhite ? base.mixed(with: ink, 0.055) : base
            raised = base.mixed(with: .white, 0.8)
        }
        hover = panel.mixed(with: ink, 0.07)
        pressed = panel.mixed(with: ink, 0.13)
        selection = panel.mixed(with: theme.accent, isDark ? 0.26 : 0.16)
        border = panel.mixed(with: ink, isDark ? 0.11 : 0.14)
        borderStrong = panel.mixed(with: ink, isDark ? 0.24 : 0.28)

        let surfaces = [workspace, panel, chrome, raised, hover, selection]
        text = ink.readable(on: surfaces, ratio: 7, toward: extreme)
        textSecondary = panel.mixed(with: ink, 0.72).readable(on: surfaces, ratio: 5.5, toward: extreme)
        textTertiary = panel.mixed(with: ink, 0.55).readable(on: surfaces, ratio: 4.5, toward: extreme)
        textDisabled = panel.mixed(with: ink, 0.4)

        accentText = theme.accent.readable(on: surfaces, ratio: 4.5, toward: extreme)
        // White text where the accent is close to dark enough for it; the fill then moves the last bit.
        let takesWhite = RGB.white.contrast(with: theme.accent) >= 4
        onAccent = takesWhite ? .white : RGB(0x0B0B0C)
        accent = theme.accent.readable(on: [onAccent], ratio: 4.5, toward: takesWhite ? .black : .white)
        focus = theme.accent.readable(on: surfaces, ratio: 3, toward: extreme)

        func status(_ hex: UInt32) -> RGB { RGB(hex).readable(on: surfaces, ratio: 4.5, toward: extreme) }
        success = status(isDark ? 0x4CC38A : 0x18794E)
        warning = status(isDark ? 0xF1A10D : 0x915930)
        destructive = status(isDark ? 0xFF6369 : 0xCD2B31)
    }
}

extension EnvironmentValues {
    @Entry var palette = Theme.standard.palette(.dark)
}
