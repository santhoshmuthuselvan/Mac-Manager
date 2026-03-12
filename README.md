#  Mac EnvManager

**Mac EnvManager** is a premium, high-performance macOS desktop application designed to streamline the developer experience. It provides a stunning, high-fidelity interface for managing Homebrew packages, development environments, and system services, powered by a local-first architecture and integrated AI intelligence.

![Mac EnvManager Hero Image](https://raw.githubusercontent.com/mac-env-manager/assets/main/hero.png) *(Placeholder for your future screenshot)*

## ✨ Key Features

### 🧠 AI Smart Command Assistant (`Cmd + K`)
A floating, natural-language-ready command palette powered by **OpenRouter (Llama 3)**.
- **Natural Language Intent**: Type "Setup a Web Dev environment" and watch it recommend and batch-install tools.
- **Dynamic suggestions**: Resolves actions across the entire app (Screens, Stacks, Packages).

### 🍱 Developer Stacks
One-click environment provisioning. 
- **Pre-configured toolsets**: Web Development, Mobile (Flutter/iOS/Android), Backend (Go/Rust), and Data Science.
- **Customizable installs**: Choose exactly which tools from a stack to install.

### 🔍 Discover & Install
A beautiful visual registry for the entire Homebrew ecosystem.
- **Rich Media**: High-quality icons for thousands of formulae and casks.
- **Micro-animations**: Premium hover effects and satisfying installation feedback.

### 🛠️ Maintenance & Services
Keep your Mac lean and healthy.
- **One-tap Maintenance**: `brew cleanup`, `brew update`, and `brew doctor` via a gorgeous Maintenance dashboard.
- **Service Management**: Start, stop, and monitor background services like Redis, PostgreSQL, and Nginx.

## 🚀 Tech Stack

- **Frontend**: Flutter (3.x) for high-performance desktop rendering.
- **State Management**: `Provider` + `AppState` patterns.
- **Animations**: `flutter_animate` for high-fidelity micro-interactions.
- **AI Engine**: OpenRouter REST API integration (supporting any model, optimized for Llama 3).
- **Backend**: Direct shell integration with `zsh` and `Homebrew`.

## 🛠️ Installation

### Prerequisites
- macOS 12.0+
- [Homebrew](https://brew.sh/) installed.
- [Flutter SDK](https://docs.flutter.dev/get-started/install/macos) (for building from source).

### Getting Started
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/mac_manager.git
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run -d macos
   ```

## 🔐 AI Configuration
To enable the Smart Command Assistant:
1. Open the **Command Palette** (`Cmd + K`).
2. Click the **Settings icon** (⚙️).
3. Paste your **OpenRouter API Key**.
4. Toggle **AI Intelligence** ON.

---

Built with ❤️ for the Mac Power User.
