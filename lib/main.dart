import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/search_screen.dart';
import 'services/settings_manager.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => SettingsManager(),
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsManager>(context);

    return MaterialApp(
      title: 'WorldExplorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFfffafa),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4169e1),
          foregroundColor: Color(0xFFfffafa),
          titleTextStyle: TextStyle(color: Color(0xFFfffafa), fontSize: 20, fontWeight: FontWeight.bold),
        ),
        cardColor: const Color(0xFFffffff),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF0d0d0d)),
          bodyMedium: TextStyle(color: Color(0xFF0d0d0d)),
          titleLarge: TextStyle(color: Color(0xFF0d0d0d)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF696969)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF696969)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF696969)),
          ),
          labelStyle: const TextStyle(color: Color(0xFF0d0d0d)),
          prefixIconColor: const Color(0xFF0d0d0d),
          filled: true,
          fillColor: const Color(0xFFf5f5f5),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4169e1),
            foregroundColor: const Color(0xFFfffafa),
          ),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0d0d0d),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4169e1),
          foregroundColor: Color(0xFFfffafa),
          titleTextStyle: TextStyle(color: Color(0xFFfffafa), fontSize: 20),
        ),
        cardColor: const Color(0xFF1e1e1e),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFFfffafa)),
          bodyMedium: TextStyle(color: Color(0xFFfffafa)),
          titleLarge: TextStyle(color: Color(0xFFfffafa)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF696969)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF696969)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF696969)),
          ),
          labelStyle: const TextStyle(color: Color(0xFFfffafa)),
          prefixIconColor: const Color(0xFFfffafa),
          filled: true,
          fillColor: const Color(0xFF121212),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4169e1),
            foregroundColor: const Color(0xFFfffafa),
          ),
        ),
      ),
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SearchScreen(),
    );
  }
}