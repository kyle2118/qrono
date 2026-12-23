import AppKit
import Observation

/// App-wide preferences and window layout, saved to UserDefaults as they change.
@MainActor @Observable
final class AppModel {
    private enum Key {
        static let theme = "theme", appearance = "appearance", shortcuts = "shortcuts", layout = "panelLayout"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var theme: Theme { didSet { defaults.set(theme.rawValue, forKey: Key.theme) } }
    var appearance: Appearance {
        didSet {
            defaults.set(appearance.rawValue, forKey: Key.appearance)
            applyAppearance()
        }
    }
    var shortcuts: ShortcutMap { didSet { save(shortcuts, Key.shortcuts) } }
    /// Changes many times a second during a drag, so the views call `saveLayout()` when one ends.
    var layout: PanelLayout

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        theme = defaults.string(forKey: Key.theme).flatMap(Theme.init) ?? .standard
        appearance = defaults.string(forKey: Key.appearance).flatMap(Appearance.init) ?? .system
        shortcuts = Self.load(Key.shortcuts, from: defaults) ?? ShortcutMap()
        layout = Self.load(Key.layout, from: defaults) ?? PanelLayout()
    }

    func toggle(_ panel: Panel) {
        if layout.open.remove(panel) == nil { layout.open.insert(panel) }
        saveLayout()
    }

    func saveLayout() { save(layout, Key.layout) }

    /// Sets the whole app's appearance, so menus and system dialogs match the windows.
    func applyAppearance() { NSApp?.appearance = appearance.nsAppearance }

    private func save(_ value: some Encodable, _ key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func load<Value: Decodable>(_ key: String, from defaults: UserDefaults) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }
}
