import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../data/content_repository.dart';
import '../models/content.dart';
import '../services/consent_service.dart';
import '../services/purchase_service.dart';
import '../services/unlock_service.dart';
import '../theme/app_theme.dart';
import '../widgets/unlock_sheet.dart';
import 'board_screen.dart';
import 'legal_screen.dart';
import 'mode_select_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<Chapter>> _chapters;

  @override
  void initState() {
    super.initState();
    _chapters = ContentRepository.instance.loadChapters();
    _chapters.then((chapters) {
      final ids = chapters
          .map((c) => AppConfig.productIdForChapter(c.id))
          .toSet()
        ..add(AppConfig.productUnlockAll);
      PurchaseService.instance.loadProducts(ids);
    });
  }

  void _onMenu(BuildContext context, String value) {
    if (value == 'mode') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ModeSelectScreen(fromHome: true)),
      );
      return;
    }
    if (value == 'ads') {
      ConsentService.instance.showPrivacyOptions();
      return;
    }
    final isPrivacy = value == 'privacy';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LegalScreen(
          title: isPrivacy ? 'Datenschutz' : 'Impressum',
          assetPath: isPrivacy
              ? 'assets/legal/datenschutz.md'
              : 'assets/legal/impressum.md',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('MatheJeopardy'),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) => _onMenu(context, value),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'privacy', child: Text('Datenschutz')),
                PopupMenuItem(value: 'imprint', child: Text('Impressum')),
                PopupMenuItem(value: 'ads', child: Text('Werbe-Einstellungen')),
                PopupMenuItem(value: 'mode', child: Text('Spielmodus wechseln')),
              ],
            ),
          ],
        ),
        body: FutureBuilder<List<Chapter>>(
          future: _chapters,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Fehler beim Laden: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final chapters = snapshot.data!;
            return ListenableBuilder(
              listenable: UnlockService.instance,
              builder: (context, child) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  const _Header(),
                  for (final group in _groupByGrade(chapters).entries) ...[
                    _GradeHeader(grade: group.key),
                    for (final chapter in group.value)
                      _ChapterCard(
                        chapter: chapter,
                        unlocked: UnlockService.instance.isUnlocked(chapter.id),
                      ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    'Kapitel 1 ist kostenlos. Weitere Kapitel kannst du einmal kaufen oder durch 5 Werbungen freischalten.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Map<int, List<Chapter>> _groupByGrade(List<Chapter> chapters) {
  final groups = <int, List<Chapter>>{};
  for (final chapter in chapters) {
    groups.putIfAbsent(chapter.grade, () => []).add(chapter);
  }
  return groups;
}

class _GradeHeader extends StatelessWidget {
  const _GradeHeader({required this.grade});

  final int grade;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
      child: Text(
        'Klasse $grade',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(4, 8, 4, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wähle dein Kapitel',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Mathe-Quiz wie bei Jeopardy · Klasse 5 bis 10 · Gymnasium BW',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.chapter, required this.unlocked});

  final Chapter chapter;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.categoryColor(chapter.number - 1);
    final ink = AppColors.onColor(color);
    final isFree = chapter.id == AppConfig.freeChapterId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            if (unlocked) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => BoardScreen(chapter: chapter)),
              );
            } else {
              showUnlockSheet(context, chapter);
            }
          },
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.7)],
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 5)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: ink.withValues(alpha: 0.15),
                    child: Icon(Icons.calculate, color: ink),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          chapter.subtitle,
                          style: TextStyle(color: ink.withValues(alpha: 0.85), fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${chapter.questionCount} Fragen${isFree ? ' · GRATIS' : ''}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: ink,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    unlocked ? Icons.play_circle_fill : Icons.lock,
                    size: 34,
                    color: ink,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
