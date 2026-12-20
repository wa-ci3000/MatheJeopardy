import 'package:flutter/material.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

/// Zeigt alle Teams mit Punkten. Ein Tipp wählt das Team aus, das antwortet.
class TeamBar extends StatelessWidget {
  const TeamBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: GameState.instance,
      builder: (context, child) {
        final state = GameState.instance;
        return SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: state.teams.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final team = state.teams[i];
              final active = i == state.activeIndex;
              return GestureDetector(
                onTap: () => state.setActive(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 132,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : Colors.white10,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? Colors.white : Colors.white24,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: active ? AppColors.ink : Colors.white,
                        ),
                      ),
                      Text(
                        '${team.score} Pkt.',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: active ? AppColors.ink : AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

Future<void> showTeamSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _TeamSheet(),
  );
}

class _TeamSheet extends StatelessWidget {
  const _TeamSheet();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: GameState.instance,
      builder: (context, child) {
        final state = GameState.instance;
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Teams',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < state.teams.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: ObjectKey(state.teams[i]),
                            initialValue: state.teams[i].name,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Team ${i + 1}',
                              labelStyle: const TextStyle(color: Colors.white70),
                              enabledBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white38),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: AppColors.accent),
                              ),
                            ),
                            onChanged: (value) => state.rename(i, value),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.white70),
                          onPressed: state.teams.length > 1
                              ? () => state.removeTeam(i)
                              : null,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.teams.length < GameState.maxTeams
                            ? state.addTeam
                            : null,
                        icon: const Icon(Icons.add),
                        label: const Text('Team hinzufügen'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Fertig'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
