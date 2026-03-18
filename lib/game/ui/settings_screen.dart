import 'package:flutter/material.dart';

import '../config/match_settings.dart';

class SettingsScreen extends StatefulWidget {
  final MatchSettings initialSettings;
  final void Function(MatchSettings settings) onStart;

  const SettingsScreen({
    super.key,
    required this.initialSettings,
    required this.onStart,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late MatchSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Center(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF16213E),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.deepPurple.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withValues(alpha: 0.15),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'DODGEBALL',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'SIMULATOR',
                style: TextStyle(
                  color: Colors.deepPurple.shade200,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 10,
                ),
              ),
              const SizedBox(height: 32),
              _SettingRow(
                label: 'Friendly Bots',
                value: _settings.friendlyBots,
                min: 0,
                max: 8,
                onChanged:
                    (v) => setState(
                      () => _settings = _settings.copyWith(friendlyBots: v),
                    ),
              ),
              const SizedBox(height: 16),
              _SettingRow(
                label: 'Enemy Bots',
                value: _settings.enemyBots,
                min: 1,
                max: 8,
                onChanged:
                    (v) => setState(
                      () => _settings = _settings.copyWith(enemyBots: v),
                    ),
              ),
              const SizedBox(height: 16),
              _SettingRow(
                label: 'Initial Balls',
                value: _settings.initialBalls,
                min: 1,
                max: 10,
                onChanged:
                    (v) => setState(
                      () => _settings = _settings.copyWith(initialBalls: v),
                    ),
              ),
              const SizedBox(height: 16),
              _SpawnIntervalRow(
                value: _settings.ballSpawnInterval,
                onChanged:
                    (v) => setState(
                      () =>
                          _settings = _settings.copyWith(ballSpawnInterval: v),
                    ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => widget.onStart(_settings),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 8,
                  ),
                  child: const Text(
                    'START MATCH',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _SettingRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        _circleButton(
          Icons.remove,
          value > min ? () => onChanged(value - 1) : null,
        ),
        Container(
          width: 44,
          alignment: Alignment.center,
          child: Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        _circleButton(
          Icons.add,
          value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }

  Widget _circleButton(IconData icon, VoidCallback? onTap) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              enabled
                  ? Colors.deepPurple.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.05),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? Colors.white : Colors.white24,
        ),
      ),
    );
  }
}

class _SpawnIntervalRow extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _SpawnIntervalRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Ball Spawn (sec)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(
          width: 160,
          child: SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Colors.deepPurple,
              inactiveTrackColor: Colors.white12,
              thumbColor: Colors.deepPurple.shade200,
              overlayColor: Colors.deepPurple.withValues(alpha: 0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: 5,
              max: 60,
              divisions: 11,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '${value.round()}s',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
