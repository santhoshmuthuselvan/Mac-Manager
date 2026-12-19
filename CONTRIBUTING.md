# Contributing to Mac EnvManager

Thank you for your interest in contributing to Mac EnvManager.

## Development Setup

1. Fork the repository and clone your fork:

   ```bash
   git clone https://github.com/<your-username>/Mac-Manager.git
   cd Mac-Manager
   ```

2. Ensure you have Flutter (Dart `^3.11.1`), Xcode, and Homebrew installed on macOS.
3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the app:

   ```bash
   flutter run -d macos
   ```

## Code Style & Checks

Before opening a pull request, run:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Making Changes

- Create a focused branch from `main` for each bug fix or feature.
- Keep pull requests small and scoped to a single change.
- Follow the existing architecture (`models/`, `services/`, `providers/`, `screens/`, `components/`).
- Add unit tests under `test/` for new or changed model/service behavior.
- Never commit API keys, `.env` files, certificates, or personal credentials.
- Avoid modifying unrelated boilerplate platform directories (`android/`, `ios/`, `linux/`, `web/`, `windows/`).

## Reporting Issues

Use the GitHub issue templates for bug reports and feature requests. For security issues, follow [SECURITY.md](SECURITY.md).
