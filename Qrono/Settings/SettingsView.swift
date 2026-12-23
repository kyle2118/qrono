import SwiftUI

struct SettingsView: View {
    enum Page: Hashable { case appearance, shortcuts }

    @State var page = Page.appearance
    @Environment(\.palette) private var palette

    var body: some View {
        TabView(selection: $page) {
            Tab("Appearance", systemImage: "paintpalette", value: Page.appearance) {
                SettingsPage { AppearanceSettings() }
            }
            Tab("Shortcuts", systemImage: "keyboard", value: Page.shortcuts) {
                SettingsPage { ShortcutSettings() }
            }
        }
        .frame(width: Size.settings.width, height: Size.settings.height)
        .toolbarBackground(palette.chrome.color, for: .windowToolbar)
        .toolbarBackgroundVisibility(.visible, for: .windowToolbar)
    }
}

/// Common padding and background for a page of settings.
struct SettingsPage<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.palette) private var palette

    var body: some View {
        content
            .padding(Space.xl)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(palette.workspace.color)
    }
}
