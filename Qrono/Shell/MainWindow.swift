import SwiftUI

/// The window: side and bottom panels around the center workspace, with draggable dividers.
struct MainWindow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette

    var body: some View {
        GeometryReader { proxy in
            shell(in: proxy.size)
        }
        .background(palette.workspace.color)
        .toolbar { toolbar }
        .toolbarBackground(palette.chrome.color, for: .windowToolbar)
        .toolbarBackgroundVisibility(.visible, for: .windowToolbar)
    }

    private func shell(in size: CGSize) -> some View {
        let layout = model.layout
        let f = layout.frames(in: size)
        let mainWidth = size.width - f.ai
        let topHeight = size.height - f.bottom

        return ZStack(alignment: .topLeading) {
            region(x: f.project, y: 0, width: mainWidth - f.project, height: topHeight) { WorkspaceView() }
            if layout.open.contains(.project) {
                region(x: 0, y: 0, width: f.project, height: topHeight) { PanelView(panel: .project) }
            }
            if layout.open.contains(.git) {
                region(x: 0, y: topHeight, width: f.git, height: f.bottom) { PanelView(panel: .git) }
            }
            if layout.open.contains(.terminal) {
                region(x: f.git, y: topHeight, width: f.terminal, height: f.bottom) { PanelView(panel: .terminal) }
            }
            if layout.open.contains(.ai) {
                region(x: mainWidth, y: 0, width: f.ai, height: size.height) { PanelView(panel: .ai) }
            }

            if layout.open.contains(.project) {
                PanelDivider(divider: .project, axis: .vertical, name: "Project Structure width", container: size)
                    .frame(height: topHeight).offset(x: f.project - Size.resizeGrip / 2)
            }
            if layout.open.isSuperset(of: [.git, .terminal]) {
                PanelDivider(divider: .gitTerminal, axis: .vertical, name: "Git and Terminal split", container: size)
                    .frame(height: f.bottom).offset(x: f.git - Size.resizeGrip / 2, y: topHeight)
            }
            if layout.bottomIsOpen {
                PanelDivider(divider: .bottom, axis: .horizontal, name: "Bottom area height", container: size)
                    .frame(width: mainWidth).offset(y: topHeight - Size.resizeGrip / 2)
            }
            if layout.open.contains(.ai) {
                PanelDivider(divider: .ai, axis: .vertical, name: "AI Agent width", container: size)
                    .frame(height: size.height).offset(x: mainWidth - Size.resizeGrip / 2)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private func region(
        x: Double, y: Double, width: Double, height: Double, @ViewBuilder content: () -> some View
    ) -> some View {
        content()
            .frame(width: max(0, width), height: max(0, height))
            .clipped()
            .offset(x: x, y: y)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if #available(macOS 26, *) {
            ToolbarItem(placement: .primaryAction) { PanelButtons() }.sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .primaryAction) { PanelButtons() }
        }
    }
}

/// Toolbar buttons that show and hide each panel.
private struct PanelButtons: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Space.xs) {
            ForEach(Panel.allCases) { panel in
                let isOpen = model.layout.open.contains(panel)
                let keys = model.shortcuts[panel.command].map { " (\($0.display))" } ?? ""
                Button { model.toggle(panel) } label: { Label(panel.title, systemImage: panel.symbol) }
                    .buttonStyle(IconButtonStyle(isOn: isOpen))
                    .help("\(isOpen ? "Hide" : "Show") \(panel.title)\(keys)")
                    .accessibilityAddTraits(isOpen ? .isSelected : [])
            }
        }
    }
}

/// A hairline with a wider invisible grip. Drag to resize, double-click for the default size.
private struct PanelDivider: View {
    let divider: PanelLayout.Divider
    let axis: Axis
    let name: String
    let container: CGSize
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette
    @State private var start: PanelLayout?
    @State private var hovering = false

    var body: some View {
        let isActive = start != nil || hovering
        Rectangle()
            .fill((isActive ? palette.accent : palette.border).color)
            .frame(width: axis == .vertical ? Size.hairline : nil, height: axis == .horizontal ? Size.hairline : nil)
            .frame(
                width: axis == .vertical ? Size.resizeGrip : nil,
                height: axis == .horizontal ? Size.resizeGrip : nil
            )
            .contentShape(.rect)
            .onHover { hovering = $0 }
            .pointerStyle(axis == .vertical ? .columnResize : .rowResize)
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { drag in
                        let origin = start ?? model.layout
                        start = origin
                        let delta = axis == .vertical ? drag.translation.width : drag.translation.height
                        model.layout = origin.moving(divider, by: delta, in: container)
                    }
                    .onEnded { _ in
                        start = nil
                        model.saveLayout()
                    }
            )
            .onTapGesture(count: 2) { commit(model.layout.resetting(divider)) }
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityAdjustableAction { direction in
                // Increment grows the panel the divider is named after.
                let grows = divider == .project || divider == .gitTerminal
                let step = (direction == .increment) == grows ? 20.0 : -20.0
                commit(model.layout.moving(divider, by: step, in: container))
            }
    }

    private func commit(_ layout: PanelLayout) {
        model.layout = layout
        model.saveLayout()
    }
}
