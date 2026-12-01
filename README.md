# Deskrawl Local Adventure

[简体中文](README.zh-CN.md)

A native Godot 4.7.2 offline single-player Windows x64 prototype. The runtime uses local profile saves and has no account login, telemetry, analytics, online game services, or remote CDN assets.

## Download for Windows

Open the [Releases](https://github.com/Long778899/file/releases) page and download `Deskrawl-Local-Windows-v0.2.0-x64.zip`. Extract it and run `Deskrawl-Local-Windows.exe`.

## Current prototype features

- Four classes with active and passive skill lists.
- Local sandbox settings for current/new-game level, skill points, attack, drops, XP, and gold.
- Equipment drops, rarity-colour coding, local inventory, equip/sell, auto-equip, and local save/load.
- A simplified route map and auto-battle loop.
- Selected art and VFX textures from the user-provided game resource package.

## Known limitations

This is an early prototype, **not a 1:1 recreation**. Original Unity skeletal animation controllers, full game logic, and per-skill matching attack/spell animations are not yet ported. Combat currently uses portrait sprites, brief procedural motion, and selected flipbook effects. The Windows executable is exported on Linux and verified as PE32+ x86-64, but has not been launched on a Windows host.

See [`README.zh-CN.md`](README.zh-CN.md), [`CHANGELOG.md`](CHANGELOG.md), [`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt), and [`docs/BUILD.md`](docs/BUILD.md).
