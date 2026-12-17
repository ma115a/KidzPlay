import 'package:flutter/material.dart';
import 'package:brain_bites/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).colorScheme.surface,
        leadingWidth: 110,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        leading: TextButton.icon(
          icon: Icon(Icons.chevron_left, size: 24),
          onPressed: () {
            Navigator.pop(context);
          },
          label: const Text(
            'Back',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Divider(
            color: Theme.of(context).dividerColor,
            height: 1.0,
            thickness: 2.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Appearance',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: themeModeNotifier,
                    builder: (context, currentMode, child) {
                      return SegmentedButton(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {currentMode},
                        onSelectionChanged: (Set<ThemeMode> selection) {
                          AppSettings.setThemeMode(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: const Text(
                    'Animations',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                ValueListenableBuilder(
                  valueListenable: animationsEnabled,
                  builder: (context, isEnabled, child) {
                    return SwitchListTile(
                      title: const Text('Enable animations'),
                      subtitle: const Text(
                        'Turn off for less stress on the eyes',
                      ),
                      secondary: Icon(
                        isEnabled ? Icons.animation : Icons.play_disabled,
                      ),
                      value: isEnabled,
                      onChanged: (bool newValue) {
                        animationsEnabled.value = newValue;
                        AppSettings.setAnimationsEnabled(newValue);
                      },
                    );
                  },
                ),
              ],
            ),
            const Divider(),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Tic Tac Toe Symbol',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: ticTacToeSymbolNotifier,
                    builder: (context, currentSymbol, child) {
                      return SegmentedButton(
                        segments: [
                          ButtonSegment(
                            value: 'X',
                            icon: Icon(Icons.close, size: 24),
                          ),
                          ButtonSegment(
                            value: 'O',
                            icon: Icon(Icons.circle_outlined, size: 24),
                          ),
                        ],
                        selected: {currentSymbol},
                        onSelectionChanged: (Set<String> selection) {
                          AppSettings.setTicTacToeSymbol(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Dots & Boxes Grid Size',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder(
                    valueListenable: dotsAndBoxesSizeNotifier,
                    builder: (context, currentSize, child) {
                      return SegmentedButton(
                        segments: [
                          ButtonSegment(value: 5, label: const Text('5x5')),
                          ButtonSegment(value: 6, label: const Text('6x6')),
                        ],
                        selected: {currentSize},
                        onSelectionChanged: (Set<int> selection) {
                          AppSettings.setDotsAndBoxesSize(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Memory Match Grid Size',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  ValueListenableBuilder(
                    valueListenable: memoryMatchGridSizeNotifier,
                    builder: (context, currentValue, child) {
                      return SegmentedButton(
                        segments: [
                          ButtonSegment(value: 4, label: const Text('4x4')),
                          ButtonSegment(value: 6, label: const Text('6x6')),
                        ],
                        selected: {currentValue},
                        onSelectionChanged: (Set<int> selection) {
                          AppSettings.setMemoryMatchGridSize(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Simon Says Grid Size',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  ValueListenableBuilder(
                    valueListenable: simonSaysGridSizeNotifier,
                    builder: (context, currentValue, child) {
                      return SegmentedButton(
                        segments: [
                          ButtonSegment(value: 3, label: const Text('3x3')),
                          ButtonSegment(value: 4, label: const Text('4x4')),
                        ],
                        selected: {currentValue},
                        onSelectionChanged: (Set<int> selection) {
                          AppSettings.setSimonSaysGridSize(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
