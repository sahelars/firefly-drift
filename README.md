# Firefly Drift

A quiet little game about bringing the dawn.

Guide a wisp of light with your mouse and drift through the night, gathering
fireflies as they wander and blink across the screen. Each firefly you gather
warms the sky a little. Gather thirty, and dawn breaks.

There are no timers, no enemies, and no way to lose — just soft pentatonic
chimes, a slowly beating drone, and a sky that brightens as you play. All
audio is synthesized at startup and every visual is drawn in code, so the
project has no art or sound assets at all.

## How to play

- **Move** — the wisp follows your mouse.
- **Gather** — drift close to a firefly and it spirals into you.
- **Goal** — gather 30 fireflies to bring the dawn, then click to drift
  through another night.

## Requirements

- [Godot 4.7](https://godotengine.org/download) (stable). No other
  dependencies — the project is pure GDScript with no addons.

## Running from the editor

Import the project folder in Godot and press **Play** (F5), or run it
headlessly from the command line:

```bash
godot --path .
```

## Building for macOS

The repo includes an export preset (`export_presets.cfg`) configured for a
universal (Apple Silicon + Intel) macOS build with ad-hoc code signing.
The `build/` output folder is not committed, so you build locally:

1. **Install the export templates** (one-time). In the Godot editor open
   **Editor → Manage Export Templates** and download the templates matching
   your editor version. Or install them from the command line:

   ```bash
   curl -L -o /tmp/templates.tpz \
     https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_export_templates.tpz
   mkdir -p "$HOME/Library/Application Support/Godot/export_templates/4.7.stable"
   unzip -j -o /tmp/templates.tpz "templates/macos.zip" "templates/version.txt" \
     -d "$HOME/Library/Application Support/Godot/export_templates/4.7.stable"
   ```

2. **Export.** From the project root:

   ```bash
   mkdir -p build
   godot --headless --path . --export-release "macOS" "build/Firefly Drift.app"
   ```

   (If `godot` isn't on your PATH, use the binary inside the app bundle:
   `/Applications/Godot.app/Contents/MacOS/Godot`.)

The result is a self-contained `build/Firefly Drift.app` you can launch from
Finder.

> **Note on Gatekeeper:** the preset uses ad-hoc signing, which is fine for
> your own machine. If you share the app, recipients may need to
> right-click → **Open** the first time, or clear the quarantine flag with
> `xattr -cr "Firefly Drift.app"`. Proper distribution requires signing and
> notarizing with an Apple Developer ID.

## Building for other platforms

Only the macOS preset is checked in. To target Windows or Linux, open
**Project → Export** in the editor, add the preset for your platform, and
export from there (or with `--export-release "<preset name>"` as above).

## Project layout

| File | Purpose |
| --- | --- |
| `main.gd` / `main.tscn` | Game flow: spawning, score, title and dawn screens |
| `player.gd` | The mouse-following wisp |
| `firefly.gd` | Firefly wandering, blinking, and capture behavior |
| `burst.gd` | Spark burst when a firefly is absorbed |
| `sky.gd` | Night-to-dawn sky rendering |
| `chimes.gd` | Procedural audio: pentatonic chimes and ambient pad |
