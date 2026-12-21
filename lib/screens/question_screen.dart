import 'package:flutter/material.dart';

import '../game/answer_checker.dart';
import '../models/content.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/team_bar.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({
    super.key,
    required this.chapter,
    required this.categoryIndex,
    required this.question,
  });

  final Chapter chapter;
  final int categoryIndex;
  final Question question;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  // Live-Modus: Lösung aufdecken, Spielemaster bewertet.
  bool _revealed = false;

  // Eingabe-Modus: Antwort eintippen, automatisch prüfen.
  final TextEditingController _controller = TextEditingController();
  bool _checked = false;
  bool _correct = false;

  bool get _isInput => GameState.instance.mode == GameMode.input;
  Category get _category => widget.chapter.categories[widget.categoryIndex];
  int get _points => widget.question.value * 100;
  String get _key =>
      '${widget.chapter.id}/${widget.categoryIndex}/${widget.question.value}';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish(bool? correct) {
    GameState.instance.finishQuestion(_key, _points, correct);
    Navigator.of(context).pop();
  }

  void _check() {
    final spec = widget.question.input;
    if (spec == null || _checked) return;
    setState(() {
      _correct = AnswerChecker.check(spec, _controller.text);
      _checked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final color = AppColors.categoryColor(widget.categoryIndex);
    final questionText = _isInput ? (q.input?.question ?? q.question) : q.question;

    return GameBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            _category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 4),
              const TeamBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      _QuestionCard(
                        color: color,
                        points: _points,
                        text: questionText,
                        imagePath: q.questionImage,
                      ),
                      const SizedBox(height: 16),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isInput
                            ? _inputSection(q)
                            : _revealed
                                ? _AnswerCard(
                                    key: const ValueKey('answer'),
                                    answer: q.answer,
                                    imagePath: q.answerImage,
                                    note: q.note,
                                  )
                                : const SizedBox(key: ValueKey('hidden')),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: _bottomBar(q),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputSection(Question q) {
    if (q.input == null) {
      return const Padding(
        key: ValueKey('no-input'),
        padding: EdgeInsets.all(12),
        child: Text(
          'Diese Frage gibt es nur im Live-Modus.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    if (!_checked) {
      return Column(
        key: const ValueKey('input'),
        children: [
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _check(),
            style: const TextStyle(
              fontSize: 20,
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: 'Deine Antwort',
              helperText:
                  'Mehrere Lösungen mit ; trennen · Brüche wie 3/4 · π als π',
              helperStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      );
    }

    final teamName = GameState.instance.activeTeam?.name ?? 'Team';
    return Column(
      key: const ValueKey('result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _correct ? AppColors.success : AppColors.danger,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            _correct
                ? '✅ Richtig! $teamName erhält $_points Punkte.'
                : '❌ Leider falsch. Es gibt 0 Punkte.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Deine Eingabe: ${_controller.text}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
        _AnswerCard(answer: q.answer, imagePath: q.answerImage, note: q.note),
      ],
    );
  }

  Widget _bottomBar(Question q) {
    if (_isInput) {
      if (!_checked) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _finish(null),
                child: const Text('Überspringen', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: q.input == null ? null : _check,
                  icon: const Icon(Icons.check),
                  label: const Text('Prüfen', style: TextStyle(fontSize: 18)),
                ),
              ),
            ),
          ],
        );
      }
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: () => _finish(_correct ? true : null),
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Weiter', style: TextStyle(fontSize: 18)),
        ),
      );
    }

    if (_revealed) {
      return _JudgeBar(points: _points, onJudge: _finish);
    }
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: () => setState(() => _revealed = true),
        icon: const Icon(Icons.visibility),
        label: const Text('Lösung anzeigen', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.color,
    required this.points,
    required this.text,
    this.imagePath,
  });

  final Color color;
  final int points;
  final String text;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: color,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              '$points Punkte',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: AppColors.onColor(color),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.35,
                  ),
                ),
                if (imagePath != null) _ImageBox(path: imagePath!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    super.key,
    required this.answer,
    this.imagePath,
    this.note,
  });

  final String answer;
  final String? imagePath;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accent, width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb, color: AppColors.ink),
              SizedBox(width: 8),
              Text(
                'LÖSUNG',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            answer,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.3,
            ),
          ),
          if (imagePath != null) _ImageBox(path: imagePath!),
          if (note != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                note!,
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ImageBox extends StatelessWidget {
  const _ImageBox({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Image.asset(
        path,
        fit: BoxFit.contain,
        height: 220,
        errorBuilder: (context, error, stackTrace) => const SizedBox(
          height: 60,
          child: Center(child: Text('Bild nicht gefunden')),
        ),
      ),
    );
  }
}

class _JudgeBar extends StatelessWidget {
  const _JudgeBar({required this.points, required this.onJudge});

  final int points;
  final void Function(bool? correct) onJudge;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: GameState.instance,
      builder: (context, child) {
        final team = GameState.instance.activeTeam;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              team == null
                  ? 'Wie war die Antwort?'
                  : '${team.name} hat geantwortet. Wie war es?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _JudgeButton(
                    label: 'Falsch',
                    sub: '−$points',
                    color: AppColors.danger,
                    onPressed: () => onJudge(false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _JudgeButton(
                    label: 'Ohne Punkte',
                    sub: '0',
                    color: Colors.white24,
                    onPressed: () => onJudge(null),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _JudgeButton(
                    label: 'Richtig',
                    sub: '+$points',
                    color: AppColors.success,
                    onPressed: () => onJudge(true),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _JudgeButton extends StatelessWidget {
  const _JudgeButton({
    required this.label,
    required this.sub,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final String sub;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              Text(sub, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}
