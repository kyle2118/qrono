import SwiftUI

struct ShortcutSettings: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette
    @State private var recorder = ShortcutRecorder()

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            Text("Click a shortcut, then press the new keys. Press Delete to remove it or Esc to cancel.")
                .font(.qCaption).foregroundStyle(palette.textTertiary.color)
            VStack(spacing: 0) {
                ForEach(AppCommand.allCases) { command in
                    if command != AppCommand.allCases.first { Hairline() }
                    row(command)
                }
            }
            .background(palette.panel.color, in: .rect(cornerRadius: Radius.card))
            .overlay { RoundedRectangle(cornerRadius: Radius.card).strokeBorder(palette.border.color) }
            HStack {
                Spacer()
                Button("Restore Defaults") {
                    recorder.stop()
                    model.shortcuts = ShortcutMap()
                }
                .buttonStyle(QButtonStyle())
                .disabled(model.shortcuts.isDefault)
            }
        }
        .onDisappear { recorder.stop() }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { _ in recorder.stop() }
    }

    private func row(_ command: AppCommand) -> some View {
        let isRecording = recorder.command == command
        return VStack(alignment: .leading, spacing: Space.sm) {
            HStack {
                Text(command.name).font(.qBody)
                Spacer()
                Button(isRecording ? "Press keys…" : model.shortcuts[command]?.display ?? "None") {
                    if isRecording { recorder.stop() } else { recorder.start(command, model: model) }
                }
                .buttonStyle(QButtonStyle(prominent: isRecording))
                .accessibilityLabel("Shortcut for \(command.name)")
                .accessibilityValue(isRecording ? "Recording" : model.shortcuts[command]?.display ?? "None")
            }
            if let rejected = recorder.rejected, rejected.command == command { message(rejected) }
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, Space.sm)
    }

    private func message(_ rejected: ShortcutRecorder.Rejected) -> some View {
        HStack(spacing: Space.sm) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(palette.warning.color)
                .accessibilityHidden(true)
            Text(rejected.explanation).foregroundStyle(palette.textSecondary.color)
            Spacer(minLength: 0)
            if case .usedBy = rejected.problem {
                Button("Reassign") {
                    model.shortcuts.assign(rejected.shortcut, to: rejected.command)
                    recorder.stop()
                }
                .buttonStyle(QButtonStyle())
            }
        }
        .font(.qCaption)
    }
}
