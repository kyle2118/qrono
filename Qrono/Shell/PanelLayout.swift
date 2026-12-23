import Foundation

/// The panels around the center workspace. Raw values are persisted: never rename them.
enum Panel: String, CaseIterable, Identifiable, Codable, Sendable {
    case project, git, terminal, ai

    var id: Self { self }

    var title: String {
        switch self {
        case .project: "Project Structure"
        case .git: "Git"
        case .terminal: "Terminal"
        case .ai: "AI Agent"
        }
    }

    var symbol: String {
        switch self {
        case .project: "sidebar.left"
        case .git: "arrow.triangle.branch"
        case .terminal: "terminal"
        case .ai: "sparkles"
        }
    }

    var command: AppCommand {
        switch self {
        case .project: .toggleProject
        case .git: .toggleGit
        case .terminal: .toggleTerminal
        case .ai: .toggleAI
        }
    }
}

/// Which panels are open and how large the user made them. `frames(in:)` fits them to a window
/// without changing the stored sizes, so panels get their size back when the window grows again.
struct PanelLayout: Codable, Equatable, Sendable {
    var open: Set<Panel> = [.project, .git]
    var projectWidth: Double = 250
    var aiWidth: Double = 320
    var bottomHeight: Double = 260
    /// Git's share of the bottom area while Git and Terminal are both open.
    var gitShare: Double = 0.6

    static let sideRange = 180.0...560.0
    static let minCenterWidth = 320.0
    static let minBottomHeight = 120.0
    static let minCenterHeight = 160.0
    static let shareRange = 0.25...0.75

    enum Divider: Hashable { case project, ai, bottom, gitTerminal }

    struct Frames: Equatable {
        var project = 0.0, ai = 0.0, bottom = 0.0, git = 0.0, terminal = 0.0
    }

    var bottomIsOpen: Bool { open.contains(.git) || open.contains(.terminal) }

    func frames(in size: CGSize) -> Frames {
        var frames = Frames()
        if open.contains(.project) { frames.project = projectWidth.clamped(to: Self.sideRange) }
        if open.contains(.ai) { frames.ai = aiWidth.clamped(to: Self.sideRange) }

        // Side panels share whatever the center can't spare, down to their minimum width.
        let available = max(0, size.width - Self.minCenterWidth)
        if frames.project + frames.ai > available {
            let minProject = open.contains(.project) ? Self.sideRange.lowerBound : 0
            let minAI = open.contains(.ai) ? Self.sideRange.lowerBound : 0
            let slack = frames.project - minProject + frames.ai - minAI
            let keep = slack > 0 ? max(0, available - minProject - minAI) / slack : 0
            frames.project = minProject + (frames.project - minProject) * keep
            frames.ai = minAI + (frames.ai - minAI) * keep
        }

        if bottomIsOpen {
            let highest = max(Self.minBottomHeight, size.height - Self.minCenterHeight)
            frames.bottom = bottomHeight.clamped(to: Self.minBottomHeight...highest)
            let width = max(0, size.width - frames.ai)
            let share = !open.contains(.terminal) ? 1 : !open.contains(.git) ? 0 : gitShare.clamped(to: Self.shareRange)
            frames.git = width * share
            frames.terminal = width - frames.git
        }
        return frames
    }

    /// Moves a divider by `delta` points (right and down are positive), starting from the layout
    /// the drag began with.
    func moving(_ divider: Divider, by delta: Double, in size: CGSize) -> PanelLayout {
        let start = frames(in: size)
        var layout = self
        switch divider {
        case .project:
            let limit = max(Self.sideRange.lowerBound, size.width - start.ai - Self.minCenterWidth)
            layout.projectWidth = (start.project + delta).clamped(to: Self.sideRange).clamped(to: 0...limit)
        case .ai:
            let limit = max(Self.sideRange.lowerBound, size.width - start.project - Self.minCenterWidth)
            layout.aiWidth = (start.ai - delta).clamped(to: Self.sideRange).clamped(to: 0...limit)
        case .bottom:
            let limit = max(Self.minBottomHeight, size.height - Self.minCenterHeight)
            layout.bottomHeight = (start.bottom - delta).clamped(to: Self.minBottomHeight...limit)
        case .gitTerminal:
            let width = start.git + start.terminal
            if width > 0 { layout.gitShare = ((start.git + delta) / width).clamped(to: Self.shareRange) }
        }
        return layout
    }

    /// Puts one divider back where it is by default.
    func resetting(_ divider: Divider) -> PanelLayout {
        var layout = self
        let standard = PanelLayout()
        switch divider {
        case .project: layout.projectWidth = standard.projectWidth
        case .ai: layout.aiWidth = standard.aiWidth
        case .bottom: layout.bottomHeight = standard.bottomHeight
        case .gitTerminal: layout.gitShare = standard.gitShare
        }
        return layout
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self { min(max(self, range.lowerBound), range.upperBound) }
}
