import AppKit
import Observation

/// Captures the next key press for a command. While recording, key presses go nowhere else, so
/// pressing an existing shortcut doesn't trigger it.
@MainActor @Observable
final class ShortcutRecorder {
    struct Rejected: Equatable {
        let command: AppCommand
        let shortcut: Shortcut
        let problem: ShortcutMap.Problem

        var explanation: String {
            switch problem {
            case .needsModifier: "\(shortcut.display) needs ⌘ or ⌃ so it doesn't get in the way of typing."
            case .reserved: "\(shortcut.display) is already used by macOS or a standard menu."
            case .usedBy(let other): "\(shortcut.display) is already used by \(other.name)."
            }
        }
    }

    private(set) var command: AppCommand?
    private(set) var rejected: Rejected?
    @ObservationIgnored private var monitor: Any?

    func start(_ command: AppCommand, model: AppModel) {
        stop()
        self.command = command
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.command != nil else { return event }
            self.handle(event, model: model)
            return nil
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        command = nil
        rejected = nil
    }

    func handle(_ event: NSEvent, model: AppModel) {
        guard let command, let shortcut = Shortcut(event: event) else { return }
        if event.modifierFlags.isDisjoint(with: [.command, .option, .control, .shift]) {
            if shortcut.key == "\u{1B}" { return stop() }
            if shortcut.key == "\u{7F}" {
                model.shortcuts.assign(nil, to: command)
                return stop()
            }
        }
        if let problem = model.shortcuts.problem(with: shortcut, for: command) {
            rejected = Rejected(command: command, shortcut: shortcut, problem: problem)
        } else {
            model.shortcuts.assign(shortcut, to: command)
            stop()
        }
    }
}
