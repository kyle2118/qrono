# Architecture

One app target and one test target, no third-party packages. The Xcode project uses synchronized
folders: a file added to `Qrono/` or `QronoTests/` joins its target without editing the project.

| Folder | Role |
|---|---|
| `Qrono/App` | `QronoApp` (scenes, theming), `AppCommands` (menu bar), `AppModel` (preferences and window layout) |
| `Qrono/Design` | `RGB` (contrast math), `Theme`, `Palette`, `Metrics` (spacing, sizes, fonts), `Components`, `QronoMark` |
| `Qrono/Shell` | `MainWindow`, `PanelLayout` (panel geometry), `PanelView`, `WorkspaceView` |
| `Qrono/Shortcuts` | `Shortcut`, `AppCommand`, `ShortcutMap` (the user's changes and conflicts) |
| `Qrono/Settings` | Settings pages and `ShortcutRecorder` |

**State.** `AppModel` is the only store. It is `@Observable`, lives on the main actor and saves to
UserDefaults as values change. Raw values of `Theme`, `Appearance`, `Panel` and `AppCommand` are
saved, so never rename them. The bundle ID `io.github.kyle2118.qrono` must also stay the same, or
users lose their settings.

**Logic stays out of views.** `PanelLayout`, `ShortcutMap` and `Palette` are plain values with tests.
Views draw them and forward input.

## Decisions

- **Palettes are derived.** Each theme has two bases and an accent. `Palette` mixes every surface, line
  and text color from them, then adjusts text until it meets a contrast ratio on every surface (7:1
  primary, 5.5:1 secondary, 4.5:1 tertiary, accent and status text). Views use semantic names, never raw colors.
- **Light themes use the base for panels and toolbar,** with a lighter tint in the center. A few bases,
  such as Graphite Cobalt's tan, are too heavy to fill the whole window.
- **The bottom area spans Project Structure and the center.** The AI sidebar is full height. Git and
  Terminal open independently and sit side by side when both are open.
- **Small windows shrink panels without changing saved sizes.** They return when the window grows.
- **A shortcut needs ⌘ or ⌃** unless it is a function key. Shortcuts that macOS or the standard menus use
  are refused. One used by another command can be reassigned.
- **App Sandbox is off,** because Qrono will run the user's Git, hooks, SSH and shell.
- **Builds are signed ad hoc** ("Sign to Run Locally"), so contributors need no Apple account.

## Tests

`./scripts/test.sh` runs everything (Swift Testing, hosted in the app). `InteractionTests` sends real mouse
and key events. `ScreenshotTests` renders the main window and both Settings pages in every theme and
appearance to `.build/screenshots`; look at them after any visual change. Tests use in-memory
preferences, except the menu shortcut test, which toggles each panel twice.
