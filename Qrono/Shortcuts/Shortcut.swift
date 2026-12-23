import AppKit
import SwiftUI

/// A key combination the user can assign to a command.
struct Shortcut: Codable, Hashable, Sendable {
    /// The unmodified key, lowercase. Function and arrow keys use AppKit's private-use characters.
    let key: String
    let command, option, control, shift: Bool

    init(_ key: String, command: Bool = true, option: Bool = false, control: Bool = false, shift: Bool = false) {
        self.key = key.lowercased()
        (self.command, self.option, self.control, self.shift) = (command, option, control, shift)
    }

    @MainActor init?(event: NSEvent) {
        guard let typed = event.charactersIgnoringModifiers, let code = typed.unicodeScalars.first?.value else { return nil }
        let isSpecial = code <= 0x20 || code == 0x7F || (0xF700...0xF8FF).contains(code)
        // Asking for the ⌘ layer gives Latin letters on non-Latin layouts, as menus do. It has no
        // useful answer for function, arrow and editing keys.
        let translated = isSpecial ? typed : event.characters(byApplyingModifiers: .command)
        guard var key = translated, key.count == 1 else { return nil }
        if key == "\u{19}" { key = "\t" }  // ⇧⇥
        let flags = event.modifierFlags
        self.init(key, command: flags.contains(.command), option: flags.contains(.option),
                  control: flags.contains(.control), shift: flags.contains(.shift))
    }

    /// Plain and ⇧/⌥ keys type text, so a shortcut needs ⌘ or ⌃ unless it is a function key.
    var hasRequiredModifier: Bool { command || control || functionKeyNumber != nil }

    var keyboardShortcut: KeyboardShortcut? {
        guard let character = key.first else { return nil }
        var modifiers: EventModifiers = []
        if command { modifiers.insert(.command) }
        if option { modifiers.insert(.option) }
        if control { modifiers.insert(.control) }
        if shift { modifiers.insert(.shift) }
        return KeyboardShortcut(KeyEquivalent(character), modifiers: modifiers)
    }

    var display: String {
        (control ? "⌃" : "") + (option ? "⌥" : "") + (shift ? "⇧" : "") + (command ? "⌘" : "") + keyName
    }

    private var functionKeyNumber: Int? {
        guard let value = key.unicodeScalars.first.map({ Int($0.value) }),
              (NSF1FunctionKey...NSF20FunctionKey).contains(value) else { return nil }
        return value - NSF1FunctionKey + 1
    }

    private var keyName: String {
        if let functionKeyNumber { return "F\(functionKeyNumber)" }
        switch key.unicodeScalars.first.map({ Int($0.value) }) {
        case NSUpArrowFunctionKey: return "↑"
        case NSDownArrowFunctionKey: return "↓"
        case NSLeftArrowFunctionKey: return "←"
        case NSRightArrowFunctionKey: return "→"
        case 0x20: return "Space"
        case 0x0D, 0x03: return "↩"
        case 0x09: return "⇥"
        case 0x7F, 0x08: return "⌫"
        case NSDeleteFunctionKey: return "⌦"
        case NSHomeFunctionKey: return "↖"
        case NSEndFunctionKey: return "↘"
        case NSPageUpFunctionKey: return "⇞"
        case NSPageDownFunctionKey: return "⇟"
        default: return key.uppercased()
        }
    }

    /// Combinations macOS or the standard menus already use.
    static let reserved: Set<Shortcut> = [
        Shortcut("q"), Shortcut("w"), Shortcut("h"), Shortcut("m"), Shortcut("`"), Shortcut("\t"), Shortcut(" "),
        Shortcut("a"), Shortcut("c"), Shortcut("v"), Shortcut("x"), Shortcut("z"), Shortcut("z", shift: true),
        Shortcut("h", option: true), Shortcut("f", control: true),
        Shortcut("3", shift: true), Shortcut("4", shift: true), Shortcut("5", shift: true),
    ]
}

/// Everything a shortcut can trigger. Raw values are persisted: never rename them.
enum AppCommand: String, CaseIterable, Identifiable, Codable, Sendable {
    case toggleProject, toggleGit, toggleTerminal, toggleAI, openSettings

    var id: Self { self }

    var name: String {
        switch self {
        case .toggleProject: "Toggle Project Structure"
        case .toggleGit: "Toggle Git"
        case .toggleTerminal: "Toggle Terminal"
        case .toggleAI: "Toggle AI Agent"
        case .openSettings: "Open Settings"
        }
    }

    var defaultShortcut: Shortcut {
        switch self {
        case .toggleProject: Shortcut("1")
        case .toggleGit: Shortcut("2")
        case .toggleTerminal: Shortcut("3")
        case .toggleAI: Shortcut("b")
        case .openSettings: Shortcut(",")
        }
    }
}
