# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-19

First official public open-source release (source-only; no signed macOS binary attached yet).

### Added
- `LICENSE` (MIT License, Copyright (c) 2026 Santhosh Muthuselvan).
- `.env.example` documenting optional OpenRouter API key configuration.
- `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, and `CHANGELOG.md`.
- GitHub issue templates (`.github/ISSUE_TEMPLATE/`), pull request template, and CI workflow (`.github/workflows/ci.yml`, pinned to Flutter `3.47.4`).
- Unit tests under `test/` for `BrewPackage`, `OutdatedPackage`, `BrewServiceItem`, `SmartCommandService`, and `IconService`.

### Changed
- Replaced hardcoded personal name in the sidebar footer (`lib/main.dart`) with generic `Local User` branding.
- Aligned `pubspec.yaml` version to `0.1.0+1` to match the `v0.1.0` release tag.
- Rewrote `README.md` to accurately reflect implemented features, requirements (`macOS 12.0+`), known limitations, and repository URL.
- Updated `pubspec.yaml` description from the default Flutter template text.
- Updated `HTTP-Referer` in `lib/services/ai_service.dart` to match the repository URL.
- Updated `PRODUCT_COPYRIGHT` in `macos/Runner/Configs/AppInfo.xcconfig`.
- Expanded `.gitignore` to exclude `.env` files, private keys, certificates, and provisioning profiles.
- Updated `analysis_options.yaml` exclusions and macOS deployment target (`12.0`) with Swift Package Manager integration.

### Fixed
- Pinned Flutter SDK to `3.47.4` in `.github/workflows/ci.yml` (`297e4f8`) to resolve `flutter pub get --enforce-lockfile` exit code `65` in GitHub Actions run `50447106016`.

### Security
- Validated URL schemes (`http`/`https`) before invoking `launchUrl` on Homebrew package homepages in `lib/components/tool_detail_dialog.dart`.

## [1.0.0+1] - 2026-03-12

Initial repository baseline (`a711035`).

### Added
- Flutter macOS desktop application scaffold with `provider`, `google_fonts`, `flutter_animate`, `url_launcher`, and `http`.
- Core screens: Dashboard, Installed Tools, Discover, Maintenance, Services, and Developer Stacks.
- `BrewService` wrapper around local `brew` CLI commands.
- Command Palette (`Cmd + K`) with local `SmartCommandService` suggestions and optional OpenRouter integration via `AiService`.
- Activity Sidebar for tracking recent operations.
