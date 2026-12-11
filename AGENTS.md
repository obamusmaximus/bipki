# AGENTS.md

Entry point for any coding agent taking over this project. The rules are not copied here, so read these files in full, in order, before changing anything:

1. **`CLAUDE.md`**: the project rules, whatever agent you are (the name is only the filename Claude Code looks for). Code conventions, session workflow, and a glossary that says which doc defines each term.
2. **`STATUS.md`**: where every mechanic stands, the current goals, what's next, known issues. Claude Code loads it through the `@STATUS.md` line in `CLAUDE.md`; other agents must open it themselves.
3. **The doc of the mechanic you will work on**, in `docs/mechanics/`. `STATUS.md` has the table. Read the doc before its scripts.

Then, only when the task needs it:

| Task | Read |
|---|---|
| Run the game, controls, folder map | `README.md` |
| Run or write a headless check | `docs/testing.md` |
| Add or change a tunable, or the tuning panel | `docs/tuning_panel.md` |
| Read or change the playtest log | `docs/playtest_log.md` |
| Discuss design, levels or progression | `GAME_DESIGN.md` |
| Update any doc | `docs/mechanics/README.md` (documenting principles) |

## Before you start
- Run `git status` and `git diff`. Uncommitted work may belong to the user or to another session: don't revert, stash or commit it unless asked.
- `tuning/*.tres` values are tuned by the user during play. Never reset or "fix" one.

## Before you finish
- Load the levels your change touches headless and check for errors (`docs/testing.md`).
- Update the mechanic's doc, then `STATUS.md`. The next agent has only the repository, not your conversation or your memory: a decision that isn't in a doc is lost.
- Write docs so any coding agent can use them, not just you: the rules are in `docs/mechanics/README.md`.
