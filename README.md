# RotorCalculator

RotorCalculator analyzes rotor performance for helicopters, autogyros, and eVTOL aircraft in hover and forward flight. Its zBET engine combines blade element theory with momentum theory.
The Android app uses Basic4android (B4A). The web app uses TypeScript and Vite.

[Open the web app](https://gitzambrano.github.io/RotorCalculator/) · [Get the Android app on Google Play](https://play.google.com/store/apps/details?id=flightdyn.rotorcalculator)

## What you can do

- Start with a UH-60 Black Hawk, Bell 206 JetRanger, Bo 105, Robinson R44, DJI Matrice 300, or generic eVTOL preset. You can also define your own rotor.
- Compare inflow models and apply tip-loss and compressibility corrections.
- Calculate thrust, torque, power, and other performance quantities.
- Plot rotor disk contours and parameter sweeps. Export plots as PNG and sweep data as CSV.
- Save custom rotors and back up or import your rotor library as TXT or JSON.
- Convert engineering units, open the offline physics manual, and choose from four display themes.

## First calculation

1. Select a rotor in **Geometry**. Edit a value to update the related geometry and results.
2. Open **Conditions**. Select an operating pair and set the flight conditions.
3. Open **Results** to read the performance values or explore plots. Tap a parameter label for help or a convertible unit to open its picker.

**Save** prompts for a rotor name. Reuse the current name to overwrite that rotor. Enter a new name to keep the original.

## Build and test

Run the web app from the repository root with Node.js 20.19+ in the 20.x series or Node.js 22.12+.

```sh
npm --prefix web ci
npm --prefix web run dev
```

Install the Python dependencies and run the automated checks from the repository root.

```sh
python -m pip install numpy pandas matplotlib pytest
python tools/verify_engine.py
python -m pytest tests
npm --prefix web test
```

Use `npm --prefix web run build` to build the web app and update the GitHub Pages files in `docs/`.

For Android, use Windows with B4A, a JDK, the Android SDK with API 36, and Pillow (`python -m pip install Pillow`). Run `.\tools\b4a_build.ps1` in PowerShell. For an IDE build, run `python tools/prepare_launcher_icon.py` before compiling [RotorCalculator.b4a](RotorCalculator.b4a). Follow the [release instructions](AGENTS.md#6-releases) for signed packages.

## Documentation

- [Aerodynamic theory and equations](docs/zBET-documentation.md)
- [Physics manual](docs/physics_help.html)
- [Symbols and units](docs/nomenclature.md)
- [Geometry and flight conditions](docs/software_requirements.md#2-geometry-and-coupled-planform-controls)
- [Results](docs/software_requirements.md#4-results-and-diagnostics) and [disk contours and parameter sweeps](docs/software_requirements.md#5-universal-plots-and-parameter-sweeps)
- [Android and web parity](docs/parity-requirements.md)
- [Working rules](AGENTS.md)

## Related repositories

| Repository | Role |
| --- | --- |
| `zBET` | Analytical rotor solver and aerodynamic reference |
| `zBEMT` | Related rotor solver for model comparison |
| `AeroCalculator` | Companion app for engineering conventions and Android and web interface patterns |

Keep project source and documentation on GitHub. Use Google Drive for exported user settings and data. Keep signing keys and private credentials in secure storage.

## License

Developed by Gustavo José Zambrano. Licensed under the [GNU General Public License v3.0](LICENSE.txt).
