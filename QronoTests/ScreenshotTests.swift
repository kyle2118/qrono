import SwiftUI
import Testing
@testable import Qrono

/// Renders the real views to `.build/screenshots` so they can be looked at after a change.
@MainActor
struct ScreenshotTests {
    static let folder = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: ".build/screenshots")

    @Test(arguments: Theme.allCases, [ColorScheme.dark, .light])
    func mainWindow(theme: Theme, scheme: ColorScheme) throws {
        try render(MainWindow(), "main-\(theme.rawValue)", theme, scheme, Size.window)
    }

    @Test func smallestWindow() throws {
        try render(MainWindow(), "small", .graphiteCobalt, .dark, Size.minWindow)
    }

    @Test(arguments: Theme.allCases, [ColorScheme.dark, .light])
    func settings(theme: Theme, scheme: ColorScheme) throws {
        try render(SettingsPage { AppearanceSettings() }, "appearance-\(theme.rawValue)", theme, scheme, Size.settings)
        try render(SettingsPage { ShortcutSettings() }, "shortcuts-\(theme.rawValue)", theme, scheme, Size.settings)
    }

    private func render(_ view: some View, _ name: String, _ theme: Theme, _ scheme: ColorScheme, _ size: CGSize) throws {
        let model = AppModel(defaults: MemoryDefaults())
        model.theme = theme
        model.layout.open = Set(Panel.allCases)
        let host = NSHostingView(rootView: view.themed(by: model).frame(width: size.width, height: size.height))
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        let bitmap = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        let png = try #require(bitmap.representation(using: .png, properties: [:]))
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        try png.write(to: Self.folder.appending(path: "\(name)-\(scheme == .dark ? "dark" : "light").png"))
    }
}
