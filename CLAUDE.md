# CLAUDE.md

Qrono is a native macOS Git client (Swift, SwiftUI). Read `Qrono-Agent-Prompt.md`, then
`docs/ARCHITECTURE.md` and `docs/MILESTONES.md`, before changing anything.

- **Never commit or push.** Kyle does all Git work. Report each finished milestone and wait for approval.
- Work on one milestone at a time. Mark anything unfinished as unavailable in the UI.
- Keep all sources and build output in this folder. No temporary files elsewhere.
- Use the tokens in `Qrono/Design`; never hard-code a color, font or size in a view.
- After a change run `./scripts/test.sh`, then look at `.build/screenshots`. `./scripts/run.sh` rebuilds and relaunches.
