import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'features/queue_analysis/presentation/providers/queue_provider.dart';
import 'features/queue_analysis/presentation/pages/input_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QueueProvider()),
      ],
      child: const QueueAnalyzerApp(),
    ),
  );
}

class QueueAnalyzerApp extends StatelessWidget {
  const QueueAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QueueSim λμ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF8A00),
          onPrimary: Colors.white,
          surface: Color(0xFF222222),
          onSurface: Colors.white,
          surfaceContainerHighest: Color(0xFF2A2A2A),
          onSurfaceVariant: Color(0xFFA0A0A0),
          outline: Color(0xFF404040),
          outlineVariant: Color(0xFF303030),
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        scaffoldBackgroundColor: const Color(0xFF222222),
      ),
      home: const InputPage(),
    );
  }
}
