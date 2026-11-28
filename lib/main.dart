import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF080D18);
    const surfaceColor = Color(0xFF14243D);
    const primaryColor = Color(0xFF2589FF);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gerenciador de Tarefas',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.dark,
          surface: surfaceColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: Color(0xFFE8F0FF),
          elevation: 0,
        ),
        cardColor: surfaceColor,
        dividerColor: Color(0xFF263B59),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: surfaceColor,
        ),
      ),
      home: const AuthScreen(),
    );
  }
}
