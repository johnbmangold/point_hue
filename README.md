# PointHue

Capture and store colors from the real world with ease. PointHue uses your camera to detect colors in real-time, allowing you to inspect color spaces, harmonies, and WCAG 2.1 contrast ratios and organize your personal color library.

## Features

- **Real-time Detection**: Capture colors instantly using your device's camera with tap-to-lock and pinch-to-zoom.
- **Color Library & History**: Save favorite colors and review recently locked colors in list or grid views with search and undoable deletion.
- **Detailed Insights**: View HEX, RGB, HSL, HSV, CMYK, color harmonies (complementary, analogous, triadic, monochromatic shades), WCAG 2.1 contrast ratios, and code export snippets.
- **Modern UI**: Built with `material_ui` and Material 3 with full light and dark system theme support.

## Tech Stack

- **Flutter & `material_ui`**: Cross-platform UI toolkit.
- **Riverpod**: Reactive state management (zero code generation).
- **GoRouter**: Declarative routing.
- **Camera**: Real-time camera preview and center-patch color extraction.
- **SharedPreferences**: Local persistence for saved colors and scan history.
- **Shorebird**: Seamless over-the-air updates.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-started/sdk/install) (`^3.13.5`)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/johnmangold/point_hue.git
   cd point_hue
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

4. **Run tests:**
   ```bash
   flutter test
   ```

## License

This project is licensed under the **MIT License**. See the [LICENSE](LICENSE) file for details.
