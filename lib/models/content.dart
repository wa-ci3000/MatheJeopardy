import 'package:flutter/foundation.dart';

@immutable
class Question {
  const Question({
    required this.value,
    required this.question,
    required this.answer,
    this.questionImage,
    this.answerImage,
    this.note,
  });

  /// Stufe 1–5. Punkte = Stufe × 100.
  final int value;
  final String question;
  final String answer;
  final String? questionImage;
  final String? answerImage;
  final String? note;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        value: json['value'] as int,
        question: json['question'] as String,
        answer: json['answer'] as String,
        questionImage: json['questionImage'] as String?,
        answerImage: json['answerImage'] as String?,
        note: json['note'] as String?,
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
