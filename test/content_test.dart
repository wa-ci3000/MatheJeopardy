import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathe_jeopardy/models/content.dart';

void main() {
  test('alle Kapitel sind vollständig und konsistent', () {
    final index = jsonDecode(
      File('assets/content/index.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final files = (index['chapters'] as List<dynamic>).cast<String>();
    expect(files, isNotEmpty);

    final ids = <String>{};
    for (final file in files) {
      final chapter = Chapter.fromJson(
        jsonDecode(File('assets/content/$file').readAsStringSync())
            as Map<String, dynamic>,
      );
      expect(ids.add(chapter.id), isTrue, reason: 'doppelte id ${chapter.id}');

      for (final category in chapter.categories) {
        final values = category.questions.map((q) => q.value).toList()..sort();
        expect(values, [1, 2, 3, 4, 5],
            reason: '${chapter.id} / ${category.name}');

        for (final question in category.questions) {
          for (final image in [question.questionImage, question.answerImage]) {
            if (image != null) {
              expect(File(image).existsSync(), isTrue, reason: image);
            }
          }
        }
      }
    }
  });
}
