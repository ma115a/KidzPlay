import 'package:flutter/material.dart';
import 'package:brain_bites/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
      body: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: animationsEnabled,
            builder: (context, isEnabled, child) {
              return SwitchListTile(
                title: const Text('Enable animations'),
                subtitle: const Text('Turn of for less stress on the eyes'),
                secondary: Icon(
                  isEnabled ? Icons.animation : Icons.play_disabled,
                ),
                value: isEnabled,
                onChanged: (bool newValue) {
                  animationsEnabled.value = newValue;
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
