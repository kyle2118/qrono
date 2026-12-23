import SwiftUI

@main
struct QronoApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        Window("Qrono", id: "main") {
            MainWindow()
                .themed(by: model)
                .frame(minWidth: Size.minWindow.width, minHeight: Size.minWindow.height)
        }
        .defaultSize(Size.window)
        .windowToolbarStyle(.unifiedCompact)
        .commands { AppCommands(model: model) }

        Settings {
            SettingsView().themed(by: model)
        }
    }
}

/// Reads the live appearance, so palettes follow macOS as well as the user's override.
private struct Themed: ViewModifier {
    let model: AppModel
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let palette = model.theme.palette(colorScheme)
        content
            .environment(model)
            .environment(\.palette, palette)
            .foregroundStyle(palette.text.color)
            .tint(palette.accent.color)
            .onAppear { model.applyAppearance() }
    }
}

extension View {
    func themed(by model: AppModel) -> some View { modifier(Themed(model: model)) }
}
