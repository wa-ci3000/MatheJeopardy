import 'dart:math' as math;

import '../models/content.dart';

/// Prüft Eingaben im Eingabe-Modus automatisch.
class AnswerChecker {
  AnswerChecker._();

  static bool check(InputSpec spec, String raw) {
    return switch (spec.kind) {
      InputKind.number => _checkNumber(spec, raw),
      InputKind.set => _checkSet(spec, raw),
      InputKind.text => _checkText(spec, raw),
    };
  }

  static bool _checkNumber(InputSpec spec, String raw) {
    if (spec.values.isEmpty) return false;
    final value = parseNumber(raw);
    if (value == null) return false;
    return (value - spec.values.first).abs() <= spec.tolerance;
  }

  static bool _checkSet(InputSpec spec, String raw) {
    final parts = raw
        .split(';')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (parts.length != spec.values.length) return false;

    final given = <double>[];
    for (final part in parts) {
      final value = parseNumber(part);
      if (value == null) return false;
      given.add(value);
    }
    final expected = [...spec.values]..sort();
    given.sort();
    for (var i = 0; i < expected.length; i++) {
      if ((given[i] - expected[i]).abs() > spec.tolerance) return false;
    }
    return true;
  }

  static bool _checkText(InputSpec spec, String raw) {
    final given = normalizeText(raw);
    if (given.isEmpty) return false;
    return spec.accept.any((accepted) => normalizeText(accepted) == given);
  }

  /// Wandelt eine Zahleingabe in einen Wert um: "3/2", "1,5", "−2", "2π", "−π/2", "5√2",
  /// "√144", "x = 3/2" oder "28 cm²". Gibt null zurück, wenn es keine Zahl ist.
  static double? parseNumber(String raw) {
    var s = raw
        .trim()
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('·', '')
        .replaceAll('×', '')
        .replaceAll('*', '')
        .replaceAll(',', '.')
        .replaceAll(' ', '');

    // Variablenzuweisung entfernen, z. B. "x=5" oder "t(x)=-4"
    final eq = s.lastIndexOf('=');
    if (eq >= 0) s = s.substring(eq + 1);

    // Einheiten am Ende entfernen, z. B. "cm²", "m", "Minuten", "%"
    s = s.replaceAll(RegExp(r'[a-zA-Z²³°%€]+$'), '');
    if (s.isEmpty) return null;

    final fraction = RegExp(r'^(-?\d+(?:\.\d+)?)/(\d+(?:\.\d+)?)$').firstMatch(s);
    if (fraction != null) {
      final denominator = double.parse(fraction.group(2)!);
      if (denominator == 0) return null;
      return double.parse(fraction.group(1)!) / denominator;
    }

    final piMatch = RegExp(r'^(-?)(\d*\.?\d*)π(?:/(\d+(?:\.\d+)?))?$').firstMatch(s);
    if (piMatch != null) {
      return _coefficient(piMatch.group(1), piMatch.group(2)) *
          math.pi /
          _denominator(piMatch.group(3));
    }

    final rootMatch = RegExp(r'^(-?)(\d*\.?\d*)√(\d+(?:\.\d+)?)$').firstMatch(s);
    if (rootMatch != null) {
      return _coefficient(rootMatch.group(1), rootMatch.group(2)) *
          math.sqrt(double.parse(rootMatch.group(3)!));
    }

    return double.tryParse(s);
  }

  static double _coefficient(String? sign, String? digits) {
    final magnitude =
        (digits == null || digits.isEmpty || digits == '.') ? 1.0 : double.parse(digits);
    return sign == '-' ? -magnitude : magnitude;
  }

  static double _denominator(String? digits) =>
      digits == null ? 1.0 : double.parse(digits);

  /// Normalisiert Text für den Vergleich: klein, ohne Leerzeichen, ohne Funktionspräfix.
  static String normalizeText(String raw) {
    var s = raw.trim().toLowerCase();
    const replacements = {
      '−': '-',
      '–': '-',
      '⁻': '-',
      '₀': '0',
      '′': "'",
      '·': '*',
      '×': '*',
      ',': '.',
      '²': '^2',
      '³': '^3',
      '⁴': '^4',
      '⁵': '^5',
      '⁶': '^6',
    };
    replacements.forEach((from, to) {
      s = s.replaceAll(from, to);
    });
    s = s.replaceAll(RegExp(r'\s+'), '');
    s = s.replaceFirst(RegExp(r'^[a-z]\([a-z]\)='), '');
    s = s.replaceFirst(RegExp(r'^[a-z]\d?='), '');
    s = s.replaceAll(RegExp(r'[.!?]+$'), '');
    return s;
  }
}
