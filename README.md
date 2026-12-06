# RotorCalculator

**RotorCalculator** is an engineering aerodynamics calculator for helicopters, autogyros, and eVTOL rotorcraft. It is available as a native Android application built with Basic4android (B4A) and as a responsive browser application built with TypeScript and Vite. The analytical and numerical **zBET engine** solves Blade Element Theory (BET) equations coupled with Momentum Theory across hover and forward flight regimes.

Developed by Gustavo José Zambrano.

- **Web Application:** [Open RotorCalculator](https://gitzambrano.github.io/RotorCalculator/)
- **Google Play:** [RotorCalculator on Google Play](https://play.google.com/store/apps/details?id=flightdyn.rotorcalculator)
- **Next Android release:** 1.37 (versionCode 22; signed APK/AAB build and Play upload pending). Web source and bundle target: 1.37.0.

---

## Aerodynamic Capabilities

- **Blade Element Theory (BET):** Performs numerical integration over the blade radius with non-uniform chord distributions and linear blade twist.
- **Inflow Models:** Implements Uniform, Coleman, Coleman-Feingold (NDARC), and Drees first-harmonic inflow gradients ($K_x, K_y$) closed with Momentum Theory.
- **Tip-Loss Corrections:** Supports None ($B = 1.0$), Fixed factor ($B = 0.97$), and dynamic Sissingh coupling ($B = 1 - \sqrt{2 C_T}/N_b$).
- **Compressibility Corrections:** Applies Prandtl-Glauert subsonic correction to the blade lift-curve slope with advancing tip Mach ($M_{\text{adv}}$) monitoring.
- **Profile Drag Integration:** Uses 2D Gauss-Legendre quadrature (16 radial nodes, 24 azimuthal nodes) for exact numerical-vectorial profile drag ($C_{H0}, C_{Q0}$).
- **Flow Angle Conventions:**
  - Horizontal: Advance ratio $\mu_x \ge 0$ and forward airspeed $V_x$.
  - Axial: Disk angle of attack $\alpha$ ($\alpha > 0$ denotes wind arriving from below), vertical climb rate $V_z$, and vertical advance ratio $\mu_z$.
- **Operating Modes (Six Prescribed Pairs):**
  - Rotor Speed + Collective Pitch ($\Omega + \Delta\theta$)
  - Rotor Speed + Target Thrust ($\Omega + T$)
  - Rotor Speed + Target Thrust Coefficient ($\Omega + C_T$)
  - Collective Pitch + Tip Speed ($\Delta\theta + \Omega R$)
  - Target Thrust + Tip Speed ($T + \Omega R$)
  - Target Thrust Coefficient + Tip Speed ($C_T + \Omega R$)

---

## User Interface and Features

- **Canonical Three-Column Grid:** Maintains a disciplined layout across Geometry, Conditions, and Results:
  $$\textbf{Column 1 (Label Button)} \quad\vert\quad \textbf{Column 2 (Value / Selector)} \quad\vert\quad \textbf{Column 3 (Unit Button)}$$
- **Contextual Technical Help & Vector Illustrations:** Tapping Column 1 opens an in-depth contextual help dialog with definitions, governing equations, typical ranges, and clean inline SVG vector illustrations for blade planform, twist & pitch, advancing/retreating disk conventions, shaft reference frame, inflow distribution, and blade element velocity triangles.
- **Bidirectionally Coupled Geometry:** All 14 geometric parameters are editable inputs in real time:
  - Changing Rotor Radius $R$ scales root and tip chords, preserving Reference Solidity $\sigma_{\text{REF}}$ and Aspect Ratio $\text{AR}$.
  - Changing Reference Solidity $\sigma_{\text{REF}}$, Actual Solidity $\sigma_{\text{act}}$, or Thrust-Weighted Solidity $\sigma_{\text{TR}}$ rescales chords while preserving Taper Ratio $c_T/c_R$.
  - Changing Reference Blade Area $A_{\text{REF}}$ or Actual Blade Area $A_{\text{act}}$ rescales chords accordingly.
  - Changing Taper Ratio $c_T/c_R$ adjusts root chord $c_R$ and tip chord $c_T$, preserving Reference Solidity $\sigma_{\text{REF}}$.
  - Changing Total Blade Twist $\theta_{\text{twist}}$ adjusts root pitch $\theta_R$ and tip pitch $\theta_T$, preserving mean blade pitch.
  - Disk Area $A_{\text{DISK}} = \pi R^2$ and Disk Loading $T/A_{\text{DISK}}$ update immediately with radius and thrust.
- **Nine Canonical Result Sections:**
  1. Primary Performance ($T, P, P_i, P_0, Q, H, Y, M_x, M_y$)
  2. Dimensionless Coefficients ($C_T, C_Q, C_{Qi}, C_{Q0}, C_H, C_{Hi}, C_{H0}, C_Y, C_{Mx}, C_{My}$)
  3. Power and Force Breakdown ($Q_i, Q_0, H_i, H_0, P_{\text{air}}, C_{Pair}$)
  4. Rotor Dynamics and Loading ($T/A_{\text{DISK}}, T/P, C_T/\sigma_{\text{TR}}, \bar{C}_L, \text{FM}, (L/D)_e$)
  5. Inflow and Wake State ($\lambda, \lambda_i, \lambda_h, \mu/\lambda, T_c, P_c, K_x, K_y, \chi, B$)
  6. Tip Kinematics and Mach ($\Omega R, M_{\text{tip}}, M_{\text{adv}}, M_{\text{ret}}, V_{\text{adv}}, V_{\text{ret}}, V_{z,\text{tot}}$)
  7. Section Diagnostics: 25% Radius ($\alpha_{\text{adv},25}, \alpha_{\text{ret},25}, \phi_{\text{adv},25}, \phi_{\text{ret},25}$)
  8. Section Diagnostics: 50% Radius ($\alpha_{\text{adv},50}, \alpha_{\text{ret},50}, \phi_{\text{adv},50}, \phi_{\text{ret},50}$)
  9. Section Diagnostics: 75% Radius and Tip ($\alpha_{\text{adv},75}, \alpha_{\text{ret},75}, \phi_{\text{adv},75}, \phi_{\text{ret},75}, \alpha_{\text{adv,tip}}, \alpha_{\text{ret,tip}}, \phi_{\text{adv,tip}}, \phi_{\text{ret,tip}}$)
- **Interactive Rotor Disk Contour Plots:**
  - Evaluates 14 azimuthal and radial aerodynamic distributions across the full rotor disk: Angle of Attack $\alpha$, Inflow Angle $\phi$, Lift Coefficient $C_l$, Drag Coefficient $C_d$, Total Inflow Ratio $\lambda$, Induced Inflow Ratio $\lambda_i$, Induced Velocity $v_i$, Total Axial Velocity $u_P$, Tangential Velocity $u_T$, Section Normal Force $dF_N/dr$, Section In-Plane Force $dF_T/dr$, Local Mach Number $M$, Section Thrust Loading $dC_T/dx$, and Dynamic Pressure $q$.
  - Smooth continuous bilinear interpolation over the rotor disk area without pixelation artifacts.
  - Large rotor disk rendering with delicate dashed concentric radius guides ($0.25R, 0.50R, 0.75R$), cutout boundary, outer perimeter at $R=1$, and quadrant lines.
  - Cardinal flight orientation azimuth labels ($180^\circ$ Fore, $0^\circ$ Aft, $90^\circ$ Adv., $270^\circ$ Ret.) with safe viewport clearances.
  - Prominent horizontal Jet colorbar with strictly 2 significant figures across min, mid, and max legend values.
  - Real-time active operating point banner ($\mu_x, V_x, \mu_z$) and single/batch PNG export ("EXPORT PNG", "EXPORT ALL PNG").
- **Universal Parameter Sweeps:** Generates multi-curve parametric sweeps vs advance ratio ($\mu_x$) across all 61 output quantities, with a user-defined sweep maximum (including $\mu_x > 1$):
  - Five curve families: Inflow Models, Constant $\alpha$ set, Constant $V_z$ set, Constant $\mu_z$ set, and Active Rotor.
  - Five trim modes: No Trim (Fixed Controls), Trimmed Collective (Every Point), Trimmed Rotor Speed (Every Point), Fixed Collective (Hover Only), Fixed Rotor Speed (Hover Only).
  - Interactive static plots with tap readouts, multi-theme palettes, and single/batch PNG export ("EXPORT PNG", "EXPORT ALL PNG") plus CSV export.
- **Rotor Management and Storage:** Every SAVE opens a rotor-name dialog; reusing the active name overwrites it, and choosing a different name creates a separate rotor.
  - Built-in factory presets: UH-60 Black Hawk, Bell 206 JetRanger, Bo 105, Robinson R44, DJI Matrice 300, and Generic eVTOL.
  - Full CRUD operations: Create, Read, Update, Duplicate, and Delete custom rotors.
  - Versioned database backup and sharing via structured text files (`.txt`) and JSON (`.json`) with interactive conflict resolution (Rename, Replace, Skip).
- **Engineering Tools:**
  - Built-in engineering unit converter with 14 forward/reverse physical modes and Swap.
  - Bundled offline MathML physics manuals (`physics_help.html`, `physics_help_light.html`, `physics_help_midnight.html`).
- **Four High-Contrast Themes:** Default Dark, Light, Midnight Blue, and Sepia.

---

## Documentation

- **Software Requirements:** Refer to [`docs/software_requirements.md`](docs/software_requirements.md) for formal functional requirements and engineering specifications.
- **Coding Governance:** Refer to [`AGENTS.md`](AGENTS.md) for architectural rules, test gates, and design standards.
- **Canonical Nomenclature:** Refer to [`docs/nomenclature.md`](docs/nomenclature.md) for the binding list of symbols, descriptions, units, and abbreviations.
- **Aerodynamic Reference:** Refer to [`docs/zBET-documentation.md`](docs/zBET-documentation.md) for mathematical derivations and aerodynamic formulas.
- **Platform Parity:** Refer to [`docs/parity-requirements.md`](docs/parity-requirements.md) for Android APK and Web application equivalence audits.

---

## Repository Structure

```text
RotorCalculator.b4a         Main B4A project and Android application logic
zBETEngine.bas              Pure numerical zBET aerodynamic calculation engine
RotorStorage.bas            Rotor geometry database and file interchange
RotorPopups.bas             Airfoil database, technical popups, and sweep plotting
RotorNames.bas              Canonical nomenclature, symbol definitions, and help texts
clsSheet.bas                Themed bottom sheets for help, choices, confirmations, and input
Files/                      Android runtime assets, layouts, and offline manuals

web/                        TypeScript / Vite responsive browser application
docs/                       Technical documentation and GitHub Pages deployment
tests/                      Python and TypeScript numerical verification suites
tools/                      Automated verification scripts, build tools, and store uploaders
store/                      Google Play Store metadata, graphics, and release artifacts
```

---

## Verification and Quality Gates

All modifications must pass formal automated test suites:

1. **Physical Engine Verification:**
   ```bash
   python tools/verify_engine.py
   pytest tests
   ```
   Validates momentum balance closure ($|f(\lambda_i)| < 10^{-13}$), bidirectional coupling laws, and 100% of golden reference cases against `tools/zBET.py`.

2. **Web Application Test Suite:**
   ```bash
   npm --prefix web test
   npm --prefix web run build
   ```
   Validates numerical parity, storage contracts, and browser components.

3. **Android B4A Compilation:**
   Validates error-free compilation of `RotorCalculator.b4a` targeting Android 16 (API 36).

GitHub Actions runs only the lightweight checks of steps 1 and 2 (`verify_engine.py`, `pytest`, `tsc --noEmit`, `npm test`). B4A compilation, emulator UI QA (`tools/ci_ui_qa.sh`) and visual verification run offline. `python tools/play_status.py` shows the Google Play bundles and tracks without changing anything.

### Preparing the signed Android 1.37 submission

The canonical Play Store launcher artwork is `store/icon.png` (identical to
`web/public/icon.png`); `Files/icon_header.png` supplies the transparent
rotor emblem for the adaptive foreground (with safe-zone padding). `tools/prepare_launcher_icon.py` generates B4A `icon/` resources
before scripted builds using Pillow (this output is deliberately Git-ignored). For a manual
B4A IDE compilation run `python tools/prepare_launcher_icon.py` first.

`tools/verify_launcher_icon.py` checks source images and verifies **decoded
pixels actually packaged** in the APK and AAB against the canonical artwork;
wrong or missing icons fail the release gate.

On a Windows workstation with B4A, JDK, Android SDK, the original Play upload keystore, and B4A dependencies, run from the exact checked-out `main` source. **Do not place signing passwords, keystores, or service-account JSON in Git.**

```powershell
$env:B4A_BUILDER = "C:\Program Files\Anywhere Software\B4A\B4ABuilder.exe"
$env:B4A_KEY_FILE = "<path to the local RotorCalculator upload keystore>"
$env:B4A_KEY_ALIAS = "rotorcalculator"
$env:B4A_KEY_PASSWORD = "<read securely from your local credential manager>"
$env:ANDROID_HOME = "C:\Android\sdk"
.\tools\prepare_play_release.ps1
```

The script checks Android/web/release version parity, compiles a **signed APK and a signed AAB**, verifies APK metadata and both signatures, then generates a SHA-256 manifest in the ignored `scratch/release-1.37/artifacts/` directory. Complete Gate 2 device/emulator QA before uploading.

To validate a candidate upload (requires your private Play service-account key), use:

```powershell
python tools/upload_playstore.py --aab scratch/release-1.37/artifacts/RotorCalculator-1.37-signed.aab --track internal --status draft --validate-only
```

Keep the release in draft and submit to a Google Play track only after the package has passed validation. The source repository cannot create a legitimately signed AAB without the existing private upload key and licensed B4A build environment.


---

## License

RotorCalculator is licensed under the GNU General Public License v3.0. See [LICENSE.txt](LICENSE.txt).
Copyright © Gustavo José Zambrano.

## Repositórios relacionados — mapa do ecossistema

Esses projetos fazem parte do mesmo ambiente, mas têm fontes da verdade diferentes. Antes de modificar um protocolo, interface, integração ou deploy, consulte o README e o AGENTS do repositório da outra ponta. Não replique código ou configuração sem verificar quem é responsável pelo componente.

| Repositório (Windows) | Responsabilidade / dependência |
|---|---|
| `zBET` | Motor físico BET acoplado ao modelo de momento; referência analítica |
| `zBEMT` | Ferramentas BET/BEMT afins; conferir diferenças antes de reutilizar |
| `AeroCalculator` | Aplicativo irmão, convenções e UI Android/Web |

The B4A build consumes generated launcher resources in `icon/`. The source images live in `Icons/`. Keep the generated directory while building, or regenerate it with `tools/prepare_launcher_icon.py` when needed.

## Source and configuration backups

Use [GitHub](https://github.com/gitzambrano/RotorCalculator) for source and project documentation. Google Drive is reserved for user configuration backups, such as exported app settings or data. Keep signing keys and private credentials in their designated secure storage.
