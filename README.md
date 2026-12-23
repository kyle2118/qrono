# Qrono

A fast, native Git client and lightweight developer workspace for macOS, built around a branch graph
that is easy to understand. Swift and SwiftUI, Apple Silicon only, macOS 15 or later.

**Status:** early development. Milestone 1 (the app shell) is built; repositories can't be opened yet.
See [docs/MILESTONES.md](docs/MILESTONES.md).

## Build and run

You need an Apple Silicon Mac with macOS 15 or later, and Xcode 16 or later. There is no packaged
release yet, so building from source is the only way to run Qrono. There are no third-party packages.

**In Xcode:** open `Qrono.xcodeproj`, choose the **Qrono** scheme and **My Mac**, then press ⌘R (run) or ⌘U (test).

**In a terminal:**

```bash
./scripts/run.sh        # build a release Qrono.app in the repo root, quit the old copy and open the new one
./scripts/make-app.sh   # only build Qrono.app
./scripts/test.sh       # run the tests and render screenshots to .build/screenshots
```

The scripts find Xcode in `/Applications` even when the Command Line Tools are selected. If Xcode
reports missing components, finish its setup once with `sudo xcodebuild -runFirstLaunch`.
All build output stays in `.build/` and `Qrono.app`, which Git ignores.

## Using it

| Shortcut | Action |
|---|---|
| ⌘1 | Show or hide Project Structure |
| ⌘2 | Show or hide Git |
| ⌘3 | Show or hide Terminal |
| ⌘B | Show or hide the AI agent |
| ⌘, | Settings |

Every shortcut can be changed in Settings → Shortcuts. Drag a divider to resize a panel, or
double-click it for the default size. Settings → Appearance has six themes, each in light and dark.

## Project documents

- [Qrono-Product-Spec.md](Qrono-Product-Spec.md): requirements and milestone acceptance criteria.
- [Qrono-Design-Guide.md](Qrono-Design-Guide.md): visual system, themes and brand.
- [Qrono-Agent-Prompt.md](Qrono-Agent-Prompt.md): master instructions for coding agents.
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): how the code is organized, and why.
- [docs/MILESTONES.md](docs/MILESTONES.md): what is done and what is next.
- `assets/`: logo masters (SVG) and PNG exports.
