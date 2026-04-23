import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';
import 'package:brain_bites/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, value, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: themeModeNotifier.value,
          theme: ThemeData(
            colorScheme: .fromSeed(
              seedColor: const Color(0xFF4CAF50),
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: .fromSeed(
              seedColor: const Color(0xFF4CAF50),
              brightness: Brightness.dark,
            ),
          ),
          home: HomePage(),
        );
      },
    );
  }
}
