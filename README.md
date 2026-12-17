# BrainBites

BrainBites is a small collection of logic and memory games for kids, built with Flutter.

I made it for my diploma project. The app was built as a **demonstration piece**: its job was to show that an Android APK can be installed and run on a Linux desktop. The games had to be simple but real enough to show that touch input, animations, persistent settings, theming and multi-screen navigation all work after the APK leaves Android.

> How the APK runs on Linux is not part of this repository and is not described here.

---

## Games

| Game | Description | Modes / options |
|------|-------------|-----------------|
| **Dots & Boxes** | Draw lines between dots. Whoever closes a box claims it and gets another turn. The player with the most boxes wins. | 2 players on one device · 5×5 or 6×6 grid |
| **Tic-Tac-Toe** | The classic three-in-a-row game, with an animated winning line and confetti. | 2 players or vs Computer · play as X or O |
| **Memory Match** | Flip cards to find matching emoji pairs, using as few moves as possible. | 4×4 or 6×6 grid |
| **Retro Snake** | Steer the snake to the fruit. The snake grows and speeds up with every fruit it eats. Hitting a wall or your own tail ends the game. | On-screen D-pad · 15×15 board |
| **Simon Says** | Watch the sequence of lit tiles and repeat it. Each round adds one step to the sequence. | 3×3 or 4×4 grid |

### Game details

- **Tic-Tac-Toe computer opponent:** about 80% of the time the computer plays well. It takes a winning move if it has one, otherwise blocks yours, otherwise takes the centre. The rest of the time it picks a random square, so children can still win.
- **Retro Snake:** each fruit (🍎 🍇 🍓 🍒 🍍 🥑 🍊 🍋 🍉 🫐) has its own coloured pulse around it. The speed starts at 600 ms per step and gets 30 ms faster with each fruit, down to a limit of 150 ms.
- **Dots & Boxes:** tap near an edge of a box to draw that line. The app works out which edge you meant from where you tapped.

## Features

- **Home screen:** a responsive grid of game cards with animated background circles, Hero transitions into each game, and an animated info dialog for each game.
- **Settings**, saved between sessions with `shared_preferences`:
  - Theme: System / Light / Dark
  - Animations on or off, for a calmer screen that is easier on the eyes
  - Your Tic-Tac-Toe symbol (X or O)
  - Grid sizes for Dots & Boxes, Memory Match and Simon Says
- **Material 3** theming generated from a green seed colour, with a dark theme
- A custom app icon and native splash screen
- Layouts that adapt to different screen sizes and orientations

## Tech stack

- **Flutter** (Dart SDK `^3.11.1`) with Material 3
- Drawing with `CustomPainter` for the Dots & Boxes board, the Tic-Tac-Toe symbols and winning line, and the Snake
- [`confetti`](https://pub.dev/packages/confetti) for win celebrations
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) to store settings
- [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) and [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) for branding

Settings are shared across the app with plain `ValueNotifier`s and `ValueListenableBuilder`, without a state-management package.

## Project structure

```
lib/
├── main.dart                 # App entry, theme setup, loads saved settings
├── settings_state.dart       # Global ValueNotifiers + AppSettings (persistence)
├── models/
│   └── game_info.dart        # Metadata shown on each home-screen card
├── pages/
│   ├── home_page.dart        # Game grid + info dialogs
│   ├── settings_page.dart
│   ├── dots_and_boxes_page.dart
│   ├── tic_tac_toe.dart
│   ├── memory_match.dart
│   ├── snake_page.dart
│   └── simon_says_page.dart
├── components/
│   ├── flip_card.dart        # 3D card flip used by Memory Match
│   └── pulsing_circle.dart   # Reusable pulsing animation
└── helper/                   # CustomPainters and animated symbols
    ├── dots_and_boxes_painter.dart
    ├── snake_painter.dart
    ├── tic_tac_toe_painter.dart
    ├── animated_tic_tac_toe_symbol.dart
    ├── win_line_tic_tac_toe.dart
    └── win_line_tic_tac_toe_painter.dart
```

## Building

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) with a Dart version that satisfies `^3.11.1`.

```bash
flutter pub get

# Run on a connected device or emulator
flutter run

# Build the Android APK
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

To regenerate the icon or splash screen after changing `assets/app_icon.png`:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The standard Flutter platform folders (iOS, web, desktop) are still in the repository, but the APK was the build the project was about.

## Notes

- This is an academic demo project and is not published on any app store.
- The Android application ID is still the placeholder `com.example.brain_bites`.
- The app started out under the working name *KidzPlay* and was later renamed to BrainBites.
