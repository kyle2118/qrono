import AppKit
import SwiftUI
import Testing
@testable import Qrono

/// Sends real mouse and key events to real windows and menus.
@MainActor @Suite(.serialized)
struct InteractionTests {
    @Test func draggingDividersResizesPanels() async throws {
        let model = AppModel(defaults: MemoryDefaults())
        model.layout.open = Set(Panel.allCases)
        let size = CGSize(width: 1280, height: 800)
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: MainWindow().themed(by: model))
        window.orderFront(nil)
        defer { window.close() }
        try await Task.sleep(for: .milliseconds(300))

        let start = model.layout
        try await drag(window, from: CGPoint(x: start.projectWidth, y: 400), by: CGSize(width: 60, height: 0))
        #expect(abs(model.layout.projectWidth - start.projectWidth - 60) <= 1, "width \(model.layout)")
        try await drag(window, from: CGPoint(x: 1280 - start.aiWidth, y: 400), by: CGSize(width: -50, height: 0))
        #expect(abs(model.layout.aiWidth - start.aiWidth - 50) <= 1, "width \(model.layout)")
        try await drag(window, from: CGPoint(x: 500, y: 800 - start.bottomHeight), by: CGSize(width: 0, height: -40))
        #expect(abs(model.layout.bottomHeight - start.bottomHeight - 40) <= 1)
    }

    /// Presses each default shortcut twice through the app's real menu bar, so the state ends as it began.
    /// The scheme's test action passes `-shortcuts default`, which hides any shortcuts the user changed.
    @Test(arguments: ["1", "2", "3", "b"])
    func menuShortcutsTogglePanels(key: String) async throws {
        let command = try #require(AppCommand.allCases.first { $0.defaultShortcut.key == key })
        let panel = try #require(Panel.allCases.first { $0.command == command })
        let before = AppModel().layout.open.contains(panel)
        try press(key)
        try await Task.sleep(for: .milliseconds(100))
        #expect(AppModel().layout.open.contains(panel) == !before)
        try press(key)
        try await Task.sleep(for: .milliseconds(100))
        #expect(AppModel().layout.open.contains(panel) == before)
    }

    private func press(_ key: String) throws {
        let event = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: .command, timestamp: 0, windowNumber: 0, context: nil,
            characters: key, charactersIgnoringModifiers: key, isARepeat: false,
            keyCode: ["1": 18, "2": 19, "3": 20, "b": 11][key]!))
        #expect(NSApp.mainMenu?.performKeyEquivalent(with: event) == true)
    }

    /// `point` and `delta` use top-left coordinates.
    private func drag(_ window: NSWindow, from point: CGPoint, by delta: CGSize) async throws {
        let height = window.contentView!.bounds.height
        func send(_ type: NSEvent.EventType, _ progress: CGFloat) async throws {
            let location = CGPoint(x: point.x + delta.width * progress, y: height - point.y - delta.height * progress)
            let event = try #require(NSEvent.mouseEvent(
                with: type, location: location, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
            window.sendEvent(event)
            try await Task.sleep(for: .milliseconds(30))
        }
        try await send(.leftMouseDown, 0)
        for step in 1...5 { try await send(.leftMouseDragged, CGFloat(step) / 5) }
        try await send(.leftMouseUp, 1)
    }
}
