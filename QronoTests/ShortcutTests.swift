import AppKit
import Testing
@testable import Qrono

struct ShortcutTests {
    @Test func defaultsMatchTheSpec() {
        let map = ShortcutMap()
        #expect(AppCommand.allCases.map { map[$0]?.display } == ["⌘1", "⌘2", "⌘3", "⌘B", "⌘,"])
    }

    @Test func displayUsesMacOrder() {
        #expect(Shortcut("k", option: true, control: true, shift: true).display == "⌃⌥⇧⌘K")
        #expect(Shortcut("\u{F704}", command: false).display == "F1")
    }

    @Test func findsProblems() {
        let map = ShortcutMap()
        #expect(map.problem(with: Shortcut("2"), for: .toggleProject) == .usedBy(.toggleGit))
        #expect(map.problem(with: Shortcut("1"), for: .toggleProject) == nil)
        #expect(map.problem(with: Shortcut("q"), for: .toggleProject) == .reserved)
        #expect(map.problem(with: Shortcut("k", command: false, shift: true), for: .toggleProject) == .needsModifier)
        #expect(map.problem(with: Shortcut("\u{F704}", command: false), for: .toggleProject) == nil)
    }

    @Test func reassigningTakesTheShortcutAway() {
        var map = ShortcutMap()
        map.assign(Shortcut("2"), to: .toggleProject)
        #expect(map[.toggleProject] == Shortcut("2") && map[.toggleGit] == nil)
        map.assign(Shortcut("1"), to: .toggleProject)
        map.assign(Shortcut("2"), to: .toggleGit)
        #expect(map.isDefault)
    }
}

@MainActor
struct ShortcutRecorderTests {
    let model = AppModel(defaults: MemoryDefaults())
    let recorder = ShortcutRecorder()

    func press(_ characters: String, code: UInt16, _ flags: NSEvent.ModifierFlags = []) {
        let event = NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0, context: nil,
            characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: code)!
        recorder.handle(event, model: model)
    }

    @Test func recordsANewShortcut() {
        recorder.start(.toggleGit, model: model)
        press("\u{F708}", code: 96)  // F5
        #expect(model.shortcuts[.toggleGit]?.display == "F5")
        #expect(recorder.command == nil)
    }

    @Test func ordinaryKeysComeFromTheKeyboardLayout() {
        recorder.start(.toggleGit, model: model)
        press("!", code: 18, [.command, .shift])  // the 1 key
        #expect(model.shortcuts[.toggleGit]?.display.hasPrefix("⇧⌘") == true)
        #expect(model.shortcuts[.toggleGit]?.key != "!")
    }

    @Test func escapeKeepsAndDeleteRemoves() {
        recorder.start(.toggleGit, model: model)
        press("\u{1B}", code: 53)
        #expect(model.shortcuts.isDefault && recorder.command == nil)
        recorder.start(.toggleGit, model: model)
        press("\u{7F}", code: 51)
        #expect(model.shortcuts[.toggleGit] == nil)
    }

    @Test func aConflictWaitsForTheUser() {
        model.shortcuts.assign(Shortcut("\u{F708}", command: false), to: .toggleAI)
        recorder.start(.toggleGit, model: model)
        press("\u{F708}", code: 96)
        #expect(recorder.rejected?.problem == .usedBy(.toggleAI))
        #expect(model.shortcuts[.toggleGit] == Shortcut("2"))
        recorder.stop()
    }
}
