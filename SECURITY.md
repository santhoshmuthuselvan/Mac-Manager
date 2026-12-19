# Security Policy

## Supported Versions

Mac EnvManager is currently in pre-release / early development (`1.0.0+1` baseline). Security fixes are applied to the `main` branch.

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

Instead, please report them privately using one of the following options:

1. **GitHub Private Vulnerability Reporting** (recommended, if enabled on the repository): Go to the **Security** tab of `https://github.com/santhoshmuthuselvan/Mac-Manager` and click **Report a vulnerability**.
2. **Direct contact**: Contact the maintainer (`@santhoshmuthuselvan`) via the contact information listed on their GitHub profile.

Please include:

- A description of the vulnerability and its potential impact.
- Steps to reproduce or a minimal proof of concept.
- Affected files, versions, or macOS environment details.

## Security Architecture Notes

Contributors and users should be aware of the following design characteristics:

- **Non-sandboxed macOS app**: `com.apple.security.app-sandbox` is disabled so the app can invoke the host `brew` executable.
- **Process execution**: Commands are executed via `Process.run` / `Process.start` with argument arrays (no shell string concatenation).
- **Password prompt handling**: Interactive operations may wrap `brew` with `script -q /dev/null` to capture password prompts and forward the user's password via `stdin` in memory only. Passwords are not logged or persisted.
- **AI API key**: The optional OpenRouter API key is entered by the user at runtime and kept in memory only. It is not written to disk or committed to version control.
- **External links**: Package homepage URLs are validated to allow only `http` and `https` schemes before launching the system browser.
