import 'package:firebase_core/firebase_core.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:vibe_demo/firebase_options.dart';

import 'game/config/match_settings.dart';
import 'game/dodgeball_game.dart';
import 'game/ui/endgame_overlay.dart';
import 'game/ui/hud_overlay.dart';
import 'game/ui/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dodgeball Simulator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  MatchSettings _settings = const MatchSettings();
  DodgeballGame? _game;

  void _startGame(MatchSettings settings) {
    setState(() {
      _settings = settings;
      _game = DodgeballGame(settings: settings);
    });
  }

  void _backToMenu() {
    setState(() {
      _game = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    if (game == null) {
      return SettingsScreen(initialSettings: _settings, onStart: _startGame);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: GameWidget<DodgeballGame>(
        key: ValueKey(game),
        game: game,
        overlayBuilderMap: {
          'hud': (context, game) => HudOverlay(game: game),
          'endgame':
              (context, game) =>
                  EndgameOverlay(game: game, onMenu: _backToMenu),
        },
      ),
    );
  }
}
