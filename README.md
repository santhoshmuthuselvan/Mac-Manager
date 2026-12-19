# Mac EnvManager

A macOS desktop application built with Flutter for managing Homebrew packages, development tool stacks, maintenance tasks, and background services.

> **Project status:** Open-source early release preparation (`MIT License`). See [License](#license).

## Problem It Solves

Managing macOS development environments through the terminal requires remembering Homebrew subcommands, tracking outdated formulae and casks, toggling background services, and setting up standard developer toolsets on new machines. Mac EnvManager wraps the local `brew` CLI in a graphical desktop interface with curated developer stacks and an optional natural-language command palette.

## Features

All features below are implemented in the repository:

- **Dashboard & Installed Tools**: Lists installed Homebrew formulae and casks via `brew info --installed --json=v2` and displays detailed package metadata (version, description, homepage, dependencies, caveats, analytics when available).
- **Discover & Install**: Searches Homebrew packages (`brew search` + `brew info --json=v2`) and supports installing, upgrading, and uninstalling formulae and casks.
- **Developer Stacks**: Pre-configured toolsets with selectable formulae and casks:
  - *Web Developer* (`node`, `git`, `pnpm`, `yarn`, `visual-studio-code`, `google-chrome`, `postman`, `docker`)
  - *Mobile App Developer* (`flutter`, `cocoapods`, `android-studio`, `visual-studio-code`, `xcode`)
  - *Data Scientist* (`python@3.11`, `r`, `postgresql`, `anaconda`, `table-plus`, `docker`)
  - *Backend Engineer* (`go`, `rust`, `docker`, `mysql`, `redis`, `insomnia`, `docker`, `table-plus`)
- **Maintenance**: Lists outdated packages (`brew outdated --json=v2`), previews cleanup candidates (`brew cleanup --dry-run`), runs upgrades, executes `brew cleanup --prune=all`, and runs `brew doctor`.
- **Services**: Lists and manages Homebrew background services via `brew services list` and `brew services <action> <name>`.
- **Activity Sidebar**: Tracks up to 10 recent Homebrew operations (running, succeeded, failed) in memory.
- **Command Palette (`Cmd + K`)**:
  - Instant local suggestions for stacks, screen navigation, and Homebrew search.
  - Optional AI-assisted intent resolution via the [OpenRouter](https://openrouter.ai/) API (`meta-llama/llama-3-8b-instruct:free`).

### Known Limitations

- **macOS only**: The app invokes the host `brew` CLI directly. Other Flutter platform directories (`android/`, `ios/`, `linux/`, `web/`, `windows/`) are default template scaffolding and are not supported targets.
- **Non-sandboxed**: `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements` disable the macOS App Sandbox (`com.apple.security.app-sandbox = false`) so the app can run `brew`.
- **In-memory AI key**: Your OpenRouter API key is held in memory only for the current session and is not persisted across restarts.
- **Audio feedback stub**: `lib/services/audio_service.dart` is currently a debug-only placeholder stub.
- **No `brew update` action yet**: Maintenance covers `upgrade`, `cleanup`, and `doctor`.

## Tech Stack

- **Framework**: Flutter (`Dart SDK ^3.11.1`; verified locally with Flutter 3.47.4 / Dart 3.13.3)
- **State Management**: `provider`
- **UI & Animation**: `google_fonts`, `flutter_animate`, `cupertino_icons`
- **Networking & Links**: `http`, `url_launcher`
- **System Integration**: Direct `Process.run` / `Process.start` calls to Homebrew (`brew`)
- **Linting & Testing**: `flutter_lints`, `flutter_test`

## System Requirements

- macOS 12.0 or later (configured in `macos/Runner.xcodeproj/project.pbxproj` and `macos/Podfile`)
- [Homebrew](https://brew.sh/) installed at `/opt/homebrew/bin/brew` or `/usr/local/bin/brew`
- [Flutter SDK](https://docs.flutter.dev/get-started/install/macos) (Dart `^3.11.1`)
- Xcode (required to build the macOS desktop target)

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/santhoshmuthuselvan/Mac-Manager.git
   cd Mac-Manager
   ```

2. Install Dart and Flutter dependencies:

   ```bash
   flutter pub get
   ```

## Environment Configuration

The app does **not** require any environment variables or `.env` file to run core Homebrew features.

If you want to enable the optional AI Smart Command Assistant (`Cmd + K`):

1. Create an API key on [OpenRouter](https://openrouter.ai/).
2. Launch the app and press `Cmd + K`.
3. Click the Settings icon in the command palette.
4. Paste your OpenRouter API key and toggle **Enable AI Intelligence** on.

See `.env.example` for reference. The current build does not automatically load `.env` files at startup.

## Local Development

Run the app on macOS:

```bash
flutter run -d macos
```

## Build and Testing

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

Build the macOS app (debug):

```bash
flutter build macos --debug
```

Build the macOS app (release):

```bash
flutter build macos --release
```

## Deployment & Distribution

Release binaries are not yet published on GitHub Releases. To build a local `.app` bundle, run `flutter build macos --release`. The output is generated under `build/macos/Build/Products/Release/`.

Before distributing publicly, configure a proper bundle identifier (`macos/Runner/Configs/AppInfo.xcconfig`), Apple Developer code signing, and notarization.

## Project Structure

```text
Mac-Manager/
├── lib/
│   ├── main.dart                     # App entrypoint, theme, layout, Cmd+K shortcut
│   ├── components/                   # Reusable dialogs, sidebar, command palette
│   ├── models/                       # BrewPackage, OutdatedPackage, BrewOperation, StackDefinition
│   ├── providers/                    # AppState (ChangeNotifier)
│   ├── screens/                      # Dashboard, Installed, Discover, Maintenance, Services, Stacks
│   ├── services/                     # BrewService, AiService, SmartCommandService, IconService, AudioService
│   └── theme/                        # Color palette constants
├── macos/                            # macOS runner, entitlements, Xcode project
├── test/                             # Unit tests for models and services
├── .github/                          # Issue/PR templates and CI workflow
├── .env.example                      # Optional OpenRouter key documentation
├── pubspec.yaml                      # Package manifest and dependencies
└── analysis_options.yaml             # Dart analyzer and lint rules
```

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md) before opening a pull request.

For security vulnerabilities, please follow [SECURITY.md](SECURITY.md) instead of opening a public issue.

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

Copyright (c) 2026 Santhosh Muthuselvan.
