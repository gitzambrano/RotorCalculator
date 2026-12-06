# AGENTS.md

## 1. Sources of truth

- Follow [the aerodynamic reference](docs/zBET-documentation.md) for equations and coordinate conventions.
- Resolve conflicts in this order. Follow peer-reviewed rotary-wing literature first, then the [Python reference](tools/zBET.py), the [software requirements](docs/software_requirements.md), and the golden cases in `tests/`.
- Justify changes to inflow, radial moments, drag, compressibility, or tip loss. Verify each change against the golden cases.
- Apply ASD-STE100 principles to user documentation, manuals, help, and diagnostics. Use short, active sentences with one instruction or fact each. Follow [the nomenclature](docs/nomenclature.md).

## 2. Engine, storage, and parity

- Keep `zBETEngine.bas` and `web/src/engine.ts` independent of UI, sensors, storage, and platform APIs. Validate inputs and convert to SI before calling the engine. Pass SI or dimensionless inputs. Return immutable results. Format results in the UI layer. Keep the engine usable in test harnesses without source changes.
- Store rotor definitions in `File.DirInternal` or `localStorage` without external storage permissions. Preserve factory presets and custom rotor creation, editing, duplication, and deletion. Support TXT and JSON interchange. Validate rotor counts and provide Rename, Replace, and Skip options for conflicts.
- Maintain Android and web parity for interactions, nomenclature, equations, units, theme palettes, and help. Run `python tools/build_help.py` to update the help mirrors in `Files/`, `docs/`, and `web/public/`.

## 3. Interface

- Align the label, value, and unit columns across Geometry and Conditions. Keep column edges, control heights, and vertical centers aligned. Use label buttons for help and unit buttons for conversion. Show `–` for dimensionless values. Open a choice sheet from selectable value cells.
- Recalculate on input changes. Show symbol-first labels, values, and units in separate Results columns.
- Preserve calculation state, navigation history, scroll position, and sweep settings across Default Dark, Light, Midnight Blue, and Sepia. Maintain readable contrast in each theme.
- Support 320–768 dp, portrait and landscape, and 130% font scale. Use touch targets of about 48 dp. Allow vertical scrolling.
- Support horizontal swipes between Geometry, Conditions, and Results. Apply velocity and angle thresholds to avoid intercepting vertical scrolls. Use 15 ms haptic feedback on button taps and unit selections.

## 4. Repository workflow

- Read the [related repository map](README.md#related-repositories) before editing. Read each listed repository's README and AGENTS files. Verify affected contracts on both sides. Document any transfer of configuration or ownership.
- Verify that `main` is current before writing. Commit directly to `main`. Create branches or pull requests only when requested. Never force-push.
- Keep temporary builds, logs, captures, and diagnostics under `scratch/`. Default diagnostic scripts to that directory. Track only `scratch/.gitkeep` there. Inspect `git status` before committing and stage only intended files.

## 5. Verification

### Gate 1 — Routine edits

- Run `python tools/verify_engine.py` and require every golden case to pass. Run `npm test` in `web/`. Compile the B4A project and check for errors and null warnings.
- Limit GitHub Actions to numerical verification, pytest, `tsc --noEmit`, and web tests. Run B4A builds and device checks locally.

### Gate 2 — Visual verification and production releases

- Run this gate when the maintainer requests visual verification or before publishing a production release.
- Build a project copy under `scratch/`. Install the package on a device or dedicated AVD. Use a dedicated emulator port. Pass `adb -s <serial>` or set `ANDROID_SERIAL` for scripts.
- Check 320, 360, 393, 412, 600, and 768 dp, landscape orientations, and 130% font scale. Test swipes, pickers, theme changes, parameter sweeps, and export through the Storage Access Framework.
- Save real PNG captures in `scratch/screenshots/`. Inspect them for clipping, alignment, and text wrapping.

## 6. Releases

- Increment `#VersionCode` and update `#VersionName` before building. Keep Android, web, and release metadata in sync. Target API 36 and support API 24 or later.
- Keep keystores, PEPK keys, passwords, and service-account JSON outside Git. Set `B4A_KEY_FILE` to the upload keystore. Supply `B4A_KEY_PASSWORD` from a credential manager. Use the alias `rotorcalculator`. Set `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` for Play API access.
- Build and verify the signed APK and AAB locally from the exact source commit on `main` with [the release script](tools/prepare_play_release.ps1). Verify the packaged launcher icon against `store/icon.png` with `tools/verify_launcher_icon.py`. Keep any committed binaries matched to the release source.
- Write en-US and pt-BR notes in `docs/release_notes_<version>.txt`. Limit each language to 500 characters.
- Validate the AAB with `python tools/upload_playstore.py --aab <path> --validate-only`. Publish with that script only when the maintainer requests it. Use `python tools/play_status.py` to check bundles and tracks.
- Deliver the committed source, verified Android packages, and GitHub Pages deployment. Use GitHub Actions for validation only.
