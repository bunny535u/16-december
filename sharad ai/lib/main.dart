import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_shell.dart';
import 'services/audio_chant_service.dart';
import 'services/gemini_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = SettingsService();
  await settings.init();

  final audioService = AudioChantService();
  await audioService.init();

  final geminiService = GeminiService();

  runApp(
    SharadAiApp(
      settings: settings,
      geminiService: geminiService,
      audioService: audioService,
    ),
  );
}

class SharadAiApp extends StatelessWidget {
  final SettingsService settings;
  final GeminiService geminiService;
  final AudioChantService audioService;

  const SharadAiApp({
    super.key,
    required this.settings,
    required this.geminiService,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Sharad AI',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: settings.themeMode,
          home: HomeShell(
            settings: settings,
            geminiService: geminiService,
            audioService: audioService,
          ),
        );
      },
    );
  }
}
