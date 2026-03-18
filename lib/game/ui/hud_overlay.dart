import 'package:flutter/material.dart';

import '../dodgeball_game.dart';

class HudOverlay extends StatelessWidget {
  final DodgeballGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Team alive counts
            _TeamScoreBar(game: game),
            const Spacer(),
            // Charge indicator
            _ChargeIndicator(game: game),
            const SizedBox(height: 8),
            // Control hints
            const _ControlHints(),
          ],
        ),
      ),
    );
  }
}

class _TeamScoreBar extends StatefulWidget {
  final DodgeballGame game;
  const _TeamScoreBar({required this.game});

  @override
  State<_TeamScoreBar> createState() => _TeamScoreBarState();
}

class _TeamScoreBarState extends State<_TeamScoreBar> {
  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {});
        _tick();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final leftAlive = widget.game.matchController.leftAlive;
    final rightAlive = widget.game.matchController.rightAlive;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _teamChip('BLUE', leftAlive, const Color(0xFF1565C0)),
        const SizedBox(width: 24),
        const Text(
          'VS',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 24),
        _teamChip('RED', rightAlive, const Color(0xFFC62828)),
      ],
    );
  }

  Widget _teamChip(String label, int alive, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        '$label: $alive',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ChargeIndicator extends StatefulWidget {
  final DodgeballGame game;
  const _ChargeIndicator({required this.game});

  @override
  State<_ChargeIndicator> createState() => _ChargeIndicatorState();
}

class _ChargeIndicatorState extends State<_ChargeIndicator> {
  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) {
        setState(() {});
        _tick();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.game.humanPlayer;
    final hasBall = player.carriedBall != null;
    final isCharging = player.isCharging;

    if (!hasBall && !isCharging) return const SizedBox.shrink();

    final chargeRatio =
        isCharging ? (player.chargeTime / 1.8).clamp(0.0, 1.0) : 0.0;

    return Center(
      child: Container(
        width: 200,
        height: 16,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white24),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: isCharging ? chargeRatio : 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFFD600),
                  chargeRatio > 0.7
                      ? const Color(0xFFFF6F00)
                      : const Color(0xFFFFD600),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ControlHints extends StatelessWidget {
  const _ControlHints();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: DefaultTextStyle(
        style: TextStyle(color: Colors.white38, fontSize: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('WASD move'),
            SizedBox(width: 16),
            Text('Mouse aim'),
            SizedBox(width: 16),
            Text('Hold Space to charge & throw'),
          ],
        ),
      ),
    );
  }
}
