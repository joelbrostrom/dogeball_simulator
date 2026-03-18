import 'package:flutter/material.dart';

import '../config/game_enums.dart';
import '../dodgeball_game.dart';

class EndgameOverlay extends StatelessWidget {
  final DodgeballGame game;

  const EndgameOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final isVictory = game.matchController.state == MatchState.playerVictory;
    final title = isVictory ? 'VICTORY' : 'DEFEAT';
    final color = isVictory ? const Color(0xFF4CAF50) : const Color(0xFFF44336);
    final subtitle =
        isVictory
            ? 'All opponents eliminated!'
            : 'Your team has been eliminated.';

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color, width: 3),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => game.resetMatch(),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'PLAY AGAIN',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
