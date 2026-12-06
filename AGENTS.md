# Repository Guidelines

## Project Structure and Module Organization

Confessional is a Godot 4.7 project configured for Forward Plus. `project.godot` lives at the project root alongside the scenes, scripts, and assets. `confessionall.tscn` (two final `l` characters) contains the playable 3D booth. `confessional.tscn` is a separate scene with a single `Control` node.

The booth uses `camera_3d.gd` for mouse look and cursor capture, `grille.gd` for the procedural grille, and `candle.gd` and `candlelight.gd` for the candle mesh, flame animation, and light flicker. `confessionall.gdshader` supplies a scene material, and `icon.svg` is the project icon.

## Build and Development Commands

- `godot --editor --path .` opens the project from the repository root. Open `confessionall.tscn` and press **F6** to run it. The project currently has no main scene configured.
- `godot --path . res://confessionall.tscn` launches the booth directly.

Use the path to your Godot executable if `godot` is unavailable on `PATH`. The project has no committed export presets or separate build scripts.

## Coding Style and Naming

Save files as UTF-8 as specified in `.editorconfig`. Follow the existing GDScript style: tabs for indentation and `snake_case` for script filenames, functions, and variables. Keep Godot-generated `.uid` sidecars with their corresponding resources and keep `.godot/` cache files out of commits. No standalone formatter or linter is configured.

## Testing Guidelines

There is no automated test suite or coverage threshold. Run the booth after changes. Verify mouse look and vertical limits, press **Esc** to release the cursor, and click to recapture it. For scene or rendering changes, inspect the grille, flame animation, and light flicker in the running scene. Check the Godot debugger for errors.

## Commits and Pull Requests

Git history is unavailable in this checkout. Use short, action-oriented commit subjects. Summarize the change and list the checks you ran in the pull request. Link a relevant issue when available and include a screenshot or short clip for visible changes.
