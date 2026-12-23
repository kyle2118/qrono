import Foundation
import Testing
@testable import Qrono

/// Defaults that live only in memory, so tests never touch the user's settings or leave files behind.
final class MemoryDefaults: UserDefaults {
    private var values: [String: Any] = [:]

    override func set(_ value: Any?, forKey key: String) { values[key] = value }
    override func object(forKey key: String) -> Any? { values[key] }
    override func string(forKey key: String) -> String? { values[key] as? String }
    override func data(forKey key: String) -> Data? { values[key] as? Data }
}

@MainActor
struct AppModelTests {
    let defaults = MemoryDefaults()

    @Test func startsWithTheDefaults() {
        let model = AppModel(defaults: defaults)
        #expect(model.theme == .graphiteCobalt)
        #expect(model.appearance == .system)
        #expect(model.shortcuts.isDefault)
        #expect(model.layout == PanelLayout())
    }

    @Test func everythingSurvivesARelaunch() {
        let first = AppModel(defaults: defaults)
        first.theme = .ember
        first.shortcuts.assign(Shortcut("j"), to: .toggleAI)
        first.toggle(.ai)
        first.toggle(.git)
        first.layout.projectWidth = 333
        first.saveLayout()

        let second = AppModel(defaults: defaults)
        #expect(second.theme == .ember)
        #expect(second.shortcuts[.toggleAI] == Shortcut("j"))
        #expect(second.layout.open == [.project, .ai])
        #expect(second.layout.projectWidth == 333)
    }

    @Test func appearanceSurvivesARelaunch() {
        AppModel(defaults: defaults).appearance = .dark
        let model = AppModel(defaults: defaults)
        #expect(model.appearance == .dark)
        model.appearance = .system
    }

    @Test func damagedPreferencesFallBackToDefaults() {
        defaults.set("nonsense", forKey: "theme")
        defaults.set(Data("nonsense".utf8), forKey: "panelLayout")
        let model = AppModel(defaults: defaults)
        #expect(model.theme == .standard && model.layout == PanelLayout())
    }
}
