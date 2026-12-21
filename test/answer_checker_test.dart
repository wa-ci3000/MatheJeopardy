import 'package:flutter_test/flutter_test.dart';
import 'package:mathe_jeopardy/game/answer_checker.dart';
import 'package:mathe_jeopardy/models/content.dart';

void main() {
  const numberSpec = InputSpec(kind: InputKind.number, values: [1.5]);
  const setSpec = InputSpec(kind: InputKind.set, values: [3, -3]);
  const textSpec = InputSpec(kind: InputKind.text, accept: ['x^2+3']);

  test('Zahleingaben: Brüche, Dezimalzahlen, Variablen', () {
    expect(AnswerChecker.check(numberSpec, '3/2'), isTrue);
    expect(AnswerChecker.check(numberSpec, '1,5'), isTrue);
    expect(AnswerChecker.check(numberSpec, 'x = 3/2'), isTrue);
    expect(AnswerChecker.check(numberSpec, '2'), isFalse);
    expect(AnswerChecker.check(numberSpec, ''), isFalse);
  });

  test('Einheiten werden ignoriert', () {
    expect(AnswerChecker.parseNumber('28 cm²'), 28);
    expect(AnswerChecker.parseNumber('3500 m'), 3500);
    expect(AnswerChecker.parseNumber('135 Minuten'), 135);
  });

  test('π und Wurzeln', () {
    expect(AnswerChecker.parseNumber('2π')!, closeTo(6.2832, 0.0001));
    expect(AnswerChecker.parseNumber('-π/2')!, closeTo(-1.5708, 0.0001));
    expect(AnswerChecker.parseNumber('3π/2')!, closeTo(4.7124, 0.0001));
    expect(AnswerChecker.parseNumber('5√2')!, closeTo(7.0711, 0.0001));
    expect(AnswerChecker.parseNumber('√144'), 12);
  });

  test('Mengen unabhängig von der Reihenfolge', () {
    expect(AnswerChecker.check(setSpec, '-3; 3'), isTrue);
    expect(AnswerChecker.check(setSpec, '3;-3'), isTrue);
    expect(AnswerChecker.check(setSpec, '3'), isFalse);
    expect(AnswerChecker.check(setSpec, '3; 4'), isFalse);
  });

  test('Text wird normalisiert', () {
    expect(AnswerChecker.check(textSpec, 'f(x) = x² + 3'), isTrue);
    expect(AnswerChecker.check(textSpec, 'X^2+3'), isTrue);
    expect(AnswerChecker.check(textSpec, 'x^2+4'), isFalse);
  });
}
