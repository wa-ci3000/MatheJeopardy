import 'package:flutter/foundation.dart';

enum InputKind { number, set, text }

/// Wie eine Antwort im Eingabe-Modus geprüft wird.
@immutable
class InputSpec {
  const InputSpec({
    required this.kind,
    this.values = const [],
    this.accept = const [],
    this.tolerance = 0.001,
    this.question,
  });

  final InputKind kind;

  /// "number": erster Eintrag ist die Lösung. "set": alle Einträge, Reihenfolge egal.
  final List<double> values;

  /// "text": akzeptierte Antworten, werden normalisiert verglichen.
  final List<String> accept;

  /// Zulässige Abweichung (absolut) bei Zahlen.
  final double tolerance;

  /// Eigene Formulierung für den Eingabe-Modus, falls die Live-Frage nicht eingebbar ist.
  final String? question;

  factory InputSpec.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final kind = switch (type) {
      'number' => InputKind.number,
      'set' => InputKind.set,
      'text' => InputKind.text,
      _ => throw FormatException('Unbekannter Eingabetyp: $type'),
    };
    return InputSpec(
      kind: kind,
      values: (json['values'] as List<dynamic>? ?? const [])
          .map((e) => (e as num).toDouble())
          .toList(growable: false),
      accept: (json['accept'] as List<dynamic>? ?? const [])
          .cast<String>()
          .toList(growable: false),
      tolerance: (json['tolerance'] as num?)?.toDouble() ?? 0.001,
      question: json['question'] as String?,
    );
  }
}

@immutable
class Question {
  const Question({
    required this.value,
    required this.question,
    required this.answer,
    this.questionImage,
    this.answerImage,
    this.note,
    this.input,
  });

  /// Stufe 1–5. Punkte = Stufe × 100.
  final int value;
  final String question;
  final String answer;
  final String? questionImage;
  final String? answerImage;
  final String? note;

  /// Prüfregel für den Eingabe-Modus. Fehlt sie, ist die Frage nur im Live-Modus spielbar.
  final InputSpec? input;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        value: json['value'] as int,
        question: json['question'] as String,
        answer: json['answer'] as String,
        questionImage: json['questionImage'] as String?,
        answerImage: json['answerImage'] as String?,
        note: json['note'] as String?,
        input: json['input'] == null
            ? null
            : InputSpec.fromJson(json['input'] as Map<String, dynamic>),
      );
}

@immutable
class Category {
  const Category({required this.name, required this.questions});

  final String name;
  final List<Question> questions;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        name: json['name'] as String,
        questions: (json['questions'] as List<dynamic>)
            .map((e) => Question.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
      );
}

@immutable
class Chapter {
  const Chapter({
    required this.id,
    required this.grade,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.categories,
  });

  final String id;
  final int grade;
  final int number;
  final String title;
  final String subtitle;
  final List<Category> categories;

  int get questionCount =>
      categories.fold(0, (sum, category) => sum + category.questions.length);

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        id: json['id'] as String,
        grade: json['grade'] as int,
        number: json['number'] as int,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        categories: (json['categories'] as List<dynamic>)
            .map((e) => Category.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
      );
}
