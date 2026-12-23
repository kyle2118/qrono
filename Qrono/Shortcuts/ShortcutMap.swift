/// The user's changes on top of the default shortcuts. Only changes are stored, so later versions
/// can add commands or adjust defaults.
struct ShortcutMap: Codable, Equatable, Sendable {
    private enum Override: Codable, Equatable { case none, key(Shortcut) }

    enum Problem: Equatable {
        case needsModifier
        case reserved
        case usedBy(AppCommand)
    }

    private var overrides: [String: Override] = [:]

    subscript(command: AppCommand) -> Shortcut? {
        switch overrides[command.rawValue] {
        case .key(let shortcut): shortcut
        case .some(.none): nil
        case nil: command.defaultShortcut
        }
    }

    var isDefault: Bool { overrides.isEmpty }

    func problem(with shortcut: Shortcut, for command: AppCommand) -> Problem? {
        if !shortcut.hasRequiredModifier { return .needsModifier }
        if Shortcut.reserved.contains(shortcut) { return .reserved }
        return AppCommand.allCases.first { $0 != command && self[$0] == shortcut }.map(Problem.usedBy)
    }

    /// Assigns a shortcut (or none) and takes it away from any other command that had it.
    mutating func assign(_ shortcut: Shortcut?, to command: AppCommand) {
        if let shortcut {
            for other in AppCommand.allCases where other != command && self[other] == shortcut {
                overrides[other.rawValue] = Override.none
            }
        }
        if shortcut == command.defaultShortcut {
            overrides[command.rawValue] = nil
        } else {
            overrides[command.rawValue] = shortcut.map(Override.key) ?? Override.none
        }
    }
}
