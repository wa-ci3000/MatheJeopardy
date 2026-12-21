import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/content.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/team_bar.dart';
import 'question_screen.dart';

class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key, required this.chapter});

  final Chapter chapter;

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('Klasse ${chapter.grade} · ${GameState.instance.mode.label}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.groups),
              tooltip: 'Teams verwalten',
              onPressed: () => showTeamSheet(context),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'board') GameState.instance.resetBoard();
                if (value == 'scores') GameState.instance.resetScores();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'board', child: Text('Spielfeld zurücksetzen')),
                PopupMenuItem(value: 'scores', child: Text('Punkte zurücksetzen')),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const TeamBar(),
              const SizedBox(height: 8),
              Expanded(child: _Board(chapter: chapter)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.chapter});

  final Chapter chapter;

  static const double _colMinWidth = 96;
  static const double _headerHeight = 72;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: GameState.instance,
      builder: (context, child) => LayoutBuilder(
        builder: (context, constraints) {
          final categories = chapter.categories;
          final rows = categories.fold<int>(
            0,
            (maxRows, c) => math.max(maxRows, c.questions.length),
          );
          final colWidth = math.max(
            _colMinWidth,
            (constraints.maxWidth - 16) / categories.length,
          );
          final available =
              constraints.maxHeight - 12 - _headerHeight - _gap - rows * _gap;
          final raw = available / rows;
          final tileHeight = raw < 56 ? 56.0 : (raw > 110 ? 110.0 : raw);

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < categories.length; c++)
                  SizedBox(
                    width: colWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        children: [
                          _CategoryHeader(
                            name: categories[c].name,
                            color: AppColors.categoryColor(c),
                            height: _headerHeight,
                          ),
                          const SizedBox(height: _gap),
                          for (final question in categories[c].questions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: _gap),
                              child: SizedBox(
                                height: tileHeight,
                                child: _ValueTile(
                                  color: AppColors.categoryColor(c),
                                  points: question.value * 100,
                                  used: GameState.instance
                                      .isUsed('${chapter.id}/$c/${question.value}'),
                                  unavailable: GameState.instance.mode == GameMode.input &&
                                      question.input == null,
                                  onTap: () => _open(context, c, question),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _open(BuildContext context, int categoryIndex, Question question) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuestionScreen(
          chapter: chapter,
          categoryIndex: categoryIndex,
          question: question,
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.name,
    required this.color,
    required this.height,
  });

  final String name;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          height: 1.1,
          fontWeight: FontWeight.w900,
          color: AppColors.onColor(color),
        ),
      ),
    );
  }
}

class _ValueTile extends StatelessWidget {
  const _ValueTile({
    required this.color,
    required this.points,
    required this.used,
    required this.unavailable,
    required this.onTap,
  });

  final Color color;
  final int points;
  final bool used;
  final bool unavailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final blocked = used || unavailable;
    return Material(
      color: blocked ? Colors.white12 : color,
      borderRadius: BorderRadius.circular(14),
      elevation: blocked ? 0 : 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: blocked ? null : onTap,
        child: Center(
          child: used
              ? const Icon(Icons.check_rounded, color: Colors.white38, size: 28)
              : unavailable
                  ? const Icon(Icons.lock_outline, color: Colors.white38, size: 24)
                  : Text(
                      '$points',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.onColor(color),
                      ),
                    ),
        ),
      ),
    );
  }
}
