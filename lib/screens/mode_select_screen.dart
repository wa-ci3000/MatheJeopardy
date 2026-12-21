import 'package:flutter/material.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

/// Auswahl des Spielmodus. Beim Start der App oder über das Menü der Startseite.
class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key, this.fromHome = false});

  final bool fromHome;

  void _select(BuildContext context, GameMode mode) {
    GameState.instance.setMode(mode);
    if (fromHome) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Spielmodus wählen'),
          automaticallyImplyLeading: fromHome,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final mode in GameMode.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ModeCard(
                  mode: mode,
                  icon: mode == GameMode.live ? Icons.record_voice_over : Icons.keyboard,
                  onTap: () => _select(context, mode),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.mode, required this.icon, required this.onTap});

  final GameMode mode;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.accent,
                child: Icon(icon, color: AppColors.ink, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.label,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mode.description,
                      style: const TextStyle(color: AppColors.ink, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
