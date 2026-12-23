import SwiftUI

/// A tool panel: header with title and close button, then its content.
struct PanelView: View {
    let panel: Panel
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Space.sm) {
                Text(panel.title).font(.qHeading).lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                Button { model.toggle(panel) } label: { Label("Hide \(panel.title)", systemImage: "xmark") }
                    .buttonStyle(IconButtonStyle())
                    .help("Hide \(panel.title)")
            }
            .padding(.leading, Space.md)
            .padding(.trailing, Space.sm)
            .frame(height: Size.panelHeader)
            Hairline()
            UnavailablePanel(panel: panel)
        }
        .background(palette.panel.color)
    }
}

/// Says plainly that a panel has no function yet and when it gets one.
private struct UnavailablePanel: View {
    let panel: Panel
    @Environment(\.palette) private var palette

    var body: some View {
        ScrollView {
            VStack(spacing: Space.sm) {
                Image(systemName: panel.symbol)
                    .font(.qPanelIcon)
                    .foregroundStyle(palette.textTertiary.color)
                    .accessibilityHidden(true)
                Text("Not available yet").font(.qLabel).foregroundStyle(palette.textSecondary.color)
                Text(plan)
                    .font(.qCaption)
                    .foregroundStyle(palette.textTertiary.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: 280)
            .padding(Space.lg)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: .infinity)
    }

    private var plan: String {
        switch panel {
        case .project: "The file tree is planned for Milestone\u{A0}6."
        case .git: "The commit graph and log are planned for Milestone\u{A0}3, and Local Changes for Milestone\u{A0}5."
        case .terminal: "The integrated terminal is planned for Milestone\u{A0}8."
        case .ai: "The coding agent is planned for Milestone\u{A0}9."
        }
    }
}
