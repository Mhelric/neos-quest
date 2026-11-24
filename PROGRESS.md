# PROGRESS

## Completed in last session
- Initialized the Godot 4.7 project. `project.godot` sets the viewport, stretch mode, Nearest filter, renderer, 8 named collision layers and the input map.
- Created the folder structure, design docs in `docs/`, `CLAUDE.md`, `.gitignore`, `.gitattributes` and `.editorconfig`.
- Initialized the Git repo on `main` and made the first commit.

## Current active file & exact next task
- Phase 1, step 1 (Core Autoloads):
  - Create `scripts/autoload/game_state.gd` to track `has_sword`, `has_shield`, `hearts` and `sols`.
  - Create `scripts/autoload/scene_transition.gd`.
  - Register both as autoloads.

## Known bugs / pending tests
- No main scene is set yet, so pressing F5 asks you to pick one.
