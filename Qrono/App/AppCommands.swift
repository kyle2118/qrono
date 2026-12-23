import SwiftUI

/// Menu bar commands. Their key equivalents come from the user's shortcut settings.
struct AppCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandGroup(replacing: .appSettings) {
            OpenSettingsButton()
                .keyboardShortcut(model.shortcuts[.openSettings]?.keyboardShortcut)
        }
        CommandGroup(before: .toolbar) {
            ForEach(Panel.allCases) { panel in
                Button("\(model.layout.open.contains(panel) ? "Hide" : "Show") \(panel.title)") { model.toggle(panel) }
                    .keyboardShortcut(model.shortcuts[panel.command]?.keyboardShortcut)
            }
            Divider()
        }
    }
}

private struct OpenSettingsButton: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button("Settings…") { openSettings() }
    }
}
