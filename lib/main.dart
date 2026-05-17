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
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF0058BD),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFF2771E0),
          onPrimaryContainer: Color(0xFFFEFCFF),
          secondary: Color(0xFF5C5E64),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xFFE1E2E9),
          onSecondaryContainer: Color(0xFF191C21),
          surface: Color(0xFFF8F9FA),
          onSurface: Color(0xFF191C1D),
          surfaceContainerHighest: Color(0xFFE1E3E4),
          onSurfaceVariant: Color(0xFF424753),
          outline: Color(0xFF727785),
          outlineVariant: Color(0xFFC2C6D6),
          error: Color(0xFFBA1A1A),
          onError: Color(0xFFFFFFFF),
        ),
        textTheme: GoogleFonts.interTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
      home: const InputPage(),
    );
  }
}
