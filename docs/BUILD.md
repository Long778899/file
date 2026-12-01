# Build and test guide

## Required toolchain

- Godot Engine 4.7.2 (matching project version)
- Windows Desktop x86_64 export templates for producing a Windows executable
- Git for publishing source changes

## Import and verify

From the project root:

```sh
godot --headless --path . --editor --quit
godot --headless --path . --check-only --script res://scripts/main.gd
godot --headless --path . --script res://tests/state_test.gd
godot --headless --path . --script res://tests/scene_test.gd
```

For a rendered smoke capture on Linux with Xvfb:

```sh
xvfb-run -a godot --path . --script res://tests/visual_capture.gd
```

## Export Windows x64

```sh
godot --headless --path . --export-release "Windows Desktop" build/Deskrawl-Local-Windows.exe
```

The preset embeds project data in the executable. The Linux build host cannot verify actual startup on Windows; run the resulting EXE on a Windows machine before labeling it Windows-runtime-tested.

## Local save

The game reads and writes `user://profile.json` using Godot's per-user application data directory. Tests use separate temporary profile paths and remove them afterward.
