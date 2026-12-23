import SwiftUI

/// The center area. Until repositories can be opened it introduces the app and its shortcuts.
struct WorkspaceView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette

    var body: some View {
        ScrollView {
            VStack(spacing: Space.xl) {
                VStack(spacing: Space.sm) {
                    QronoMark().frame(width: Size.mark, height: Size.mark)
                    Text("Qrono").font(.qTitle)
                    Text("Opening and cloning repositories is not available yet. It is planned for Milestone\u{A0}2.")
                        .font(.qBody)
                        .foregroundStyle(palette.textSecondary.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 320)
                }
                Grid(alignment: .leading, horizontalSpacing: Space.xl, verticalSpacing: Space.sm) {
                    ForEach(AppCommand.allCases) { command in
                        GridRow {
                            Text(command.name).font(.qBody).foregroundStyle(palette.textSecondary.color)
                            KeyCap(text: model.shortcuts[command]?.display ?? "None").gridColumnAlignment(.trailing)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .padding(Space.xl)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: .infinity)
        .background(palette.workspace.color)
    }
}
