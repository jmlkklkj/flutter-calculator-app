import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'theme/calculator_theme.dart';

void main() {
  runApp(const CalculatorApp());
}

/// Root widget configuring Material 3 dark/light themes for the calculator.
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: buildCalculatorTheme(Brightness.light),
      darkTheme: buildCalculatorTheme(Brightness.dark),
      home: CalculatorScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
