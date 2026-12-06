# RotorCalculator

RotorCalculator analyzes rotor performance for helicopters, autogyros, and eVTOL aircraft in hover and forward flight. Its zBET engine combines blade element theory with momentum theory.

[Open the web app](https://gitzambrano.github.io/RotorCalculator/) · [Get the Android app on Google Play](https://play.google.com/store/apps/details?id=flightdyn.rotorcalculator)

## What you can do

- Start with a preset rotor or define your own blade geometry and flight conditions.
- Compare inflow models and apply tip-loss and compressibility corrections.
- Calculate thrust, torque, power, and other performance quantities.
- Plot rotor disk contours and parameter sweeps. Export plots as PNG and sweep data as CSV.
- Save custom rotors and share them as text or JSON files.

## Build and test

Run the web app locally from the repository root.

```sh
npm --prefix web ci
npm --prefix web run dev
```

Run the automated checks from the repository root.

```sh
python tools/verify_engine.py
python -m pytest tests
npm --prefix web test
```

Use `npm --prefix web run build` to build the web app and update the GitHub Pages files in `docs/`.

For Android, run [the B4A build script](tools/b4a_build.ps1) in PowerShell on Windows. For a manual build, run `python tools/prepare_launcher_icon.py` before compiling [RotorCalculator.b4a](RotorCalculator.b4a) in B4A. Follow the [release instructions](AGENTS.md#6-releases) for signed packages.

## Documentation

- [Aerodynamic theory and equations](docs/zBET-documentation.md)
- [Symbols and units](docs/nomenclature.md)
- [Software requirements](docs/software_requirements.md)
- [Android and web parity](docs/parity-requirements.md)
- [Working rules](AGENTS.md)

## Related repositories

| Repository | Role |
| --- | --- |
| `zBET` | Analytical rotor solver and aerodynamic reference |
| `zBEMT` | Related rotor solver for model comparison |
| `AeroCalculator` | Companion app for engineering conventions and Android and web interface patterns |

Keep project source and documentation on GitHub. Use Google Drive for exported user settings and data.

## License

Developed by Gustavo José Zambrano. Licensed under the [GNU General Public License v3.0](LICENSE.txt).
