# Changelog

## 0.2.0 — Windows x64 local prototype

- Added the native Godot desktop project and Windows x64 export preset.
- Added a local sandbox settings dialog: current level/skill points, new-game presets, attack/drop/XP/gold multipliers, auto-equip toggle, and local test controls.
- Added four class skill lists, simplified route progression, auto-battle, rarity-coloured equipment and local inventory actions.
- Added 41 selected VFX textures exported from the provided Unity asset bundle, including elemental icons and flipbook sheets. Existing combat currently plays only selected generic flipbook effects; the additional exports are resources for ongoing implementation and do not mean every skill-specific effect is complete.
- Added local save/load and settings/gameplay integration tests.

### Verification

- GDScript main-script parse check: pass.
- State test suite: pass.
- Scene/settings integration test suite: pass.
- Headless main scene launch: pass.
- Windows x64 release export: generated on Linux; PE32+ x86-64 format verified, but not run on a Windows host.

### Known limitations

The original Unity skeletal animations/controllers, complete original logic, and per-skill 1:1 visual effects are not yet implemented. This is an early prototype, not an exact recreation.

## Continuing releases
For later updates, change the version, document changes and test results here, rebuild and run both suites in `docs/BUILD.md`, produce a versioned ZIP, then publish it as a GitHub Release asset in `Long778899/file`. Verify the public release page and download the uploaded asset to compare its SHA-256 with the local ZIP before announcing it.
