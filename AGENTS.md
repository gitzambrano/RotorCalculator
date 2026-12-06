# AGENTS.md

## 1. Sources of truth

- Follow [the aerodynamic reference](docs/zBET-documentation.md) for equations and coordinate conventions.
- Resolve conflicts in this order. Follow peer-reviewed rotary-wing literature first, then the [Python reference](tools/zBET.py), the [software requirements](docs/software_requirements.md), and the golden cases in `tests/`.
- Consult Johnson's *Rotorcraft Aeromechanics* (Chapters 6–7), Leishman's *Principles of Helicopter Aerodynamics* (Chapters 3 and 5), and Stepniewski and Keys' *Rotary-Wing Aerodynamics*.
- Cite the technical basis for changes to aerodynamic equations or corrections, including inflow, radial moments, drag, compressibility, and tip loss. Verify each change against the numerical reference matrix. Check the applicable requirement before changing behavior.
- Flag disagreements between the requirements, implementation, and tests before changing calculation behavior.
- Apply Simplified Technical English (ASD-STE100) to user documentation, `physics_help*.html`, contextual help, and diagnostics. Use short, active, affirmative sentences with one instruction or fact each. Use consistent terminology, unambiguous abbreviations, and [canonical symbols](docs/nomenclature.md).

## 2. Engine, storage, and parity

- Keep `zBETEngine.bas` and `web/src/engine.ts` independent of UI, sensors, storage, and platform APIs. Validate inputs and convert units before calling the engine. Pass canonical SI values, including rad and rad/s, or dimensionless inputs. Return immutable results with dimensional quantities and dimensionless coefficients. Format results in the UI layer. Keep engine source portable across test harnesses, including B4J.
- Use `RotorStorage.bas` and `web/src/storage.ts` for rotor persistence. Store data in `File.DirInternal` or `localStorage` without external storage permissions. Preserve presets and custom rotor creation, loading, editing, duplication, and deletion. Support TXT and JSON backups. Validate imported rotor counts and provide Rename, Replace, and Skip for conflicts. Follow the [interchange requirements](docs/software_requirements.md#6-rotor-storage-library-and-data-interchange).
- Treat Android and web as equal targets. Maintain [parity](docs/parity-requirements.md) in mobile interactions, nomenclature, equations, unit conversions, theme palettes, and help. Run `python tools/build_help.py` to update the help mirrors in `Files/`, `docs/`, and `web/public/` together.

## 3. Interface

- Align the label, value, and unit columns across Geometry and Conditions. Keep column edges, control heights, and vertical centers aligned. Use actionable buttons for labels and units. Open parameter help from labels and unit pickers from convertible units. Keep a neutral `–` button for dimensionless parameters. Use an editable field for numeric values and a choice sheet for selectors.
- Recalculate on input changes. Show symbol-first labels, values, and units in separate Results columns.
- Preserve calculation state, navigation history, scroll position, and sweep settings across Default Dark, Light, Midnight Blue, and Sepia. Maintain the same visual hierarchy and readable contrast in each theme.
- Support 320–768 dp, portrait and landscape, and 130% font scale. Keep touch targets at about 48 dp. Use vertical scrolling to preserve text size and touch targets on compact screens.
- Support horizontal swipes between Geometry, Conditions, and Results. Apply horizontal velocity and diagonal rejection thresholds to protect vertical scrolling. Use 15 ms haptic feedback on Android for interactive buttons, label taps, and unit selections.

## 4. Repository workflow

- Read the [related repository map](README.md#related-repositories) and each listed repository's README and AGENTS files before editing. Check ownership before reusing code or configuration. Verify affected contracts on both sides. Document any transfer of configuration or ownership.
- Verify that the checkout is on current `main` before each write. Commit source, tests, compiled web assets, and verified release artifacts directly to `main`. Create branches or pull requests only when the maintainer requests them. Force-push only when rewriting history on purpose, with `--force-with-lease`.
- Keep temporary builds, test outputs, logs, captures, and diagnostics under `scratch/`. Default diagnostic, evaluation, and capture scripts to that directory. Track only `scratch/.gitkeep` there. Inspect `git status` before each commit and stage only intended files.

## 5. Verification

### Gate 1 — Routine edits

- Apply this gate to code changes. For documentation-only edits, run only the checks the edit affects. Run `python tools/verify_engine.py` and require every golden case to pass. Run `npm test` in `web/` and require all tests to pass. Compile the B4A project and check for errors and null warnings.
- Use `tools/b4a_build.ps1` for command-line builds. For an isolated build, copy the B4A source, `Files/`, `Libraries/`, `store/`, `web/public/icon.png`, `web/package.json`, and the current `docs/release-<version>.json` into a project copy under `scratch/`. Pass the copy's project and library paths to the script.
- Reserve emulator runs, manual UI walkthroughs, and screenshot captures for Gate 2.
- Limit GitHub Actions to numerical verification, pytest, `tsc --noEmit`, and web tests. Run B4A builds and device checks locally.

### Gate 2 — Visual verification and production releases

- Run this gate only when the maintainer explicitly requests visual verification or before publishing a production release.
- Build a project copy under `scratch/`. Keep test builds out of shared `Objects/`. Install the newly built APK with `adb -s <serial> install` on a device or a dedicated AVD and port, such as `rc_gate2` on `emulator-5590`.
- Pass `-s <serial>` on every direct `adb` command. Set `ANDROID_SERIAL` for scripts. For scripted smoke checks, pass the current APK explicitly to [the local QA script](tools/ci_ui_qa.sh).
- Check 320, 360, 393, 412, 600, and 768 dp, landscape orientations, and 130% font scale. Test swipes, pickers, theme changes, parameter sweeps, and export through the Storage Access Framework.
- Save real PNG captures in `scratch/screenshots/`. Inspect them for clipping, alignment, and text wrapping.

## 6. Releases

- Increment `#VersionCode` and update `#VersionName` before building. Keep Android, web, and release metadata in sync. Target API 36 and support API 24 or later.
- Keep keystores, PEPK keys, passwords, and service-account JSON outside the checkout. Set `B4A_KEY_FILE` to the existing Play upload keystore. Supply `B4A_KEY_PASSWORD` from a credential manager. Use the alias `rotorcalculator`. Set `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` to the local key file for Play API access.
- Use the Windows B4A, JDK, Android SDK, and Pillow setup in the README. Set `ANDROID_HOME` or `ANDROID_SDK_ROOT`. Set `B4A_BUILDER` if the builder is outside its standard install folder.
- Run `.\tools\prepare_play_release.ps1` from the exact committed source on `main`. The script replaces `scratch/release-<version>/` and stages the signed APK, signed AAB, and SHA-256 manifest in its `artifacts/` directory.
- Verify the APK metadata, both signatures, and the packaged icon pixels in both binaries before distribution or commit. The release script runs `tools/verify_launcher_icon.py` against the artwork in `store/icon.png`, which must match `web/public/icon.png`. Generate the ignored B4A `icon/` resources with `tools/prepare_launcher_icon.py`. Use `Files/icon_header.png` for the adaptive foreground.
- Keep any tracked APK or AAB tied to the exact validated source commit. Remove stale binaries from the release deliverables.
- Write en-US and pt-BR notes in `docs/release_notes_<version>.txt`. Limit each language to 500 characters.
- Validate the AAB with `python tools/upload_playstore.py --aab <path> --track internal --status draft --validate-only`. Keep the release in draft until validation passes. Complete Gate 2 before submitting a production release. Publish to Google Play automatically once validation and Gate 2 pass; no maintainer request is needed. Use the read-only `python tools/play_status.py` to check bundles and tracks.
- Deliver the committed source, verified Android packages, and GitHub Pages deployment. Skip ZIP packaging. Use GitHub Actions for validation only. Promote only locally verified binaries.
