# Tuning panel (debug tool)

Read this before changing the tuning panel or its diagrams, or when adding a tunable or a stats class. Name tunables, never their values.

**Scripts:** `debug/tuning/tuning_panel.gd` + `.tscn` (`TuningPanel`: tabs, Save, Reset), `tuning_fields.gd` (`TuningFields`: one row per `@export`), `tuning_preview.gd` (`TuningPreview`: the diagram column), `visuals/tuning_visual.gd` (`TuningVisual`, base of the diagrams), `visuals/tuning_visuals.gd` (`TuningVisuals`, the list of them). It edits the stats resources in `tuning/`.
**Related:** the rules for tunables are in `CLAUDE.md`; the pause menu that opens the panel is in `docs/mechanics/levels_and_hud.md`.

## How it works
- **Opening it:** Esc, then Tuning (debug builds only). The game is paused behind it.
- **Tabs:** `TuningPanel.TABS` maps each tab to its stats classes. A tab shows every `.tres` in `tuning/` of those classes, so a variant or preset gets its own header.
- **Rows:** built by reflection. `@export_group` becomes a foldable sub-label, the `##` doc comment the tooltip, and the type picks the editor (slider and number box, checkbox, colour button).
- **Editing:** edits write straight into the live resource and emit `changed`. Save writes the current tab's resources to their `.tres` files; Reset reloads them from disk.
- **Diagrams:** the column right of the tabs (`TuningPreview`) shows the setting last hovered or focused: its name, an animated diagram of what it does drawn from the live values (so dragging its slider changes the picture), and its full doc comment. Each diagram is a `TuningVisual` subclass in `debug/tuning/visuals/<area>/` that simulates or draws one scenario (a jump, a swing, a scanner sweep, the speedometer) and lists the tunables it covers in `covers()`; the one in focus is drawn orange. `TuningVisuals.SCRIPTS` lists them, and a tunable from a base stats class is found under the base class (`EnemyStats`).

## Adding to it
- **A tunable:** add the `@export` to its stats class, in a group and with a doc comment. The row appears by itself.
- **A stats class:** put its `*_default.tres` in `tuning/` and list the class in `TuningPanel.TABS`.
- **A diagram:** a new tunable gets a diagram by adding it to a diagram's `covers()`, or a new diagram listed in `SCRIPTS`.

## Diagram style
- Dark background, neutral bodies, blue motion, red enemies, orange focus. Distances use one of five fixed scales (`CLOSE`, `BODY`, `NEAR`, `FAR`, `VAST` px per metre) with a scale bar and a player figure in the corner; HUD looks draw at 1:1 px.
- A diagram reading another class's values loads its default `.tres` (`other()`, `fo()`).
- **Left without a diagram on purpose:** volumes, plain lighting energies and colours of unlit things, internals (repath interval, waypoint reach, preview steps) and the playtest log.

## Tried and passed on
- **Tuning overlay without pausing, tuning presets:** not wanted.
