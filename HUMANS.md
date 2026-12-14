# Mortar BepInEx Bridge runbook

How to build, test and package the plugin. What it does: [README.md](README.md); rules for agents: [AGENTS.md](AGENTS.md).

## Build and test

Requires the .NET SDK 10 or later (the plugin targets netstandard2.1, Unity's Mono profile).

```sh
dotnet build -c Release
dotnet test --solution MortarBepInExBridge.slnx -c Release
```

That builds the one DLL, which serves every Mono game: `src/MortarBepInExBridge/Games/<Game>/` rows are all compiled in and picked at start-up, so there is no per-game build. `scripts/verify.sh` builds once; `gate` then runs the suite against that build.

BepInEx comes from the `BepInEx.Core` package (nuget.bepinex.dev, listed in `nuget.config`). UnityEngine comes from the `UnityEngine.Modules` package (6000.6.6) on the same feed, so no game install is needed to build. Game assemblies are never committed.

`gate` from the repo root is the offline gate. `lefthook install` sets up the git hooks (needs `lefthook` and `gitleaks` on PATH).

## Packaging and release

`scripts/package.sh` builds Release once, because one DLL serves every Mono game, and writes `dist/MortarBepInExBridge-<version>.zip` (plus `.sha256`) in the layout BepInEx-format installs and Mortar read: `manifest.json`, `icon.png` (256x256) and `README.md` at the zip root, `plugins/MortarBepInExBridge.dll`, and the startup-timing patcher `patchers/MortarBepInExBridge.Patcher.dll`. It also writes `MortarBepInExBridge-<version>-nexus.zip` for Nexus Mods: the same two dlls under `BepInEx/plugins/MortarBepInExBridge/` and `BepInEx/patchers/`, unpacked into the game folder as Vortex expects. `DIST=<dir>` writes elsewhere. `assets/icon.png` is Mortar's app icon scaled to 256x256.

`<Version>` in the csproj is the only place the version is written, and `Plugin.Version` must match it. It fills `manifest.template.json`. To release: write the notes under `## [Unreleased]` in `CHANGELOG.md`, then `rgit release vX.Y.Z`: it dates the changelog, bumps both csproj files and (through `.rgit.toml`) both `Plugin.Version` constants, gates, pushes and tags with the changelog section as the annotation, which becomes the release body. A `v*` tag runs `.github/workflows/ci.yml`:

| Job | What it does |
| --- | --- |
| release | Checks the tag against the csproj version, runs `scripts/package.sh`, and attaches the zip and its checksum to a GitHub release. |
| nexus | Uploads `MortarBepInExBridge-<version>-nexus.zip` to Lethal Company (mod 25116968747323, file 8165133) and Valheim (mod 15749645078876, file 8165145) with the `NEXUSMODS_API_KEY` secret, through `Nexus-Mods/upload-action`. |
| curseforge | Uploads that same zip to Lethal Company (1747636) and Valheim (1747644) with the `CURSEFORGE_TOKEN` author token, tagged with every game version CurseForge lists for that game. CurseForge rejects a file byte-identical to one on another project, so each copy carries its own archive comment. |

The manifest declares no dependency, because each community ships its own BepInExPack (Lethal Company `BepInEx-BepInExPack`, Valheim `denikson-BepInExPack_Valheim`) and the plugin runs on any BepInEx 5.

## Install by hand

Copy `plugins/MortarBepInExBridge.dll` from the zip into `BepInEx/plugins/`, and `patchers/MortarBepInExBridge.Patcher.dll` into `BepInEx/patchers/` for startup timing.
