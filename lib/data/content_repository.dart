import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/content.dart';

/// Lädt alle Kapitel aus assets/content/ (Liste in index.json).
class ContentRepository {
  ContentRepository._();
  static final ContentRepository instance = ContentRepository._();

  List<Chapter>? _cache;

  Future<List<Chapter>> loadChapters() async {
    final cached = _cache;
    if (cached != null) return cached;

    final indexRaw = await rootBundle.loadString('assets/content/index.json');
    final index = jsonDecode(indexRaw) as Map<String, dynamic>;
    final files = (index['chapters'] as List<dynamic>).cast<String>();

    final chapters = <Chapter>[];
    for (final file in files) {
      final raw = await rootBundle.loadString('assets/content/$file');
      chapters.add(Chapter.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    chapters.sort((a, b) {
      final byGrade = a.grade.compareTo(b.grade);
      return byGrade != 0 ? byGrade : a.number.compareTo(b.number);
    });

    _cache = chapters;
    return chapters;
  }
}
