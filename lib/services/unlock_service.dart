import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Speichert, welche Kapitel freigeschaltet sind (Kauf oder 5 Werbungen).
class UnlockService extends ChangeNotifier {
  UnlockService._();
  static final UnlockService instance = UnlockService._();

  static const String _unlockedKey = 'unlocked_chapters';
  static const String _unlockAllKey = 'unlock_all';
  static const String _adViewPrefix = 'ad_views_';

  SharedPreferences? _prefs;
  final Set<String> _unlocked = {};
  bool _unlockAll = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    _unlocked.addAll(prefs.getStringList(_unlockedKey) ?? const <String>[]);
    _unlockAll = prefs.getBool(_unlockAllKey) ?? false;
  }

  bool isUnlocked(String chapterId) {
    if (AppConfig.unlockAllContent) return true;
    if (chapterId == AppConfig.freeChapterId) return true;
    return _unlockAll || _unlocked.contains(chapterId);
  }

  int adViews(String chapterId) =>
      _prefs?.getInt('$_adViewPrefix$chapterId') ?? 0;

  Future<void> unlockChapter(String chapterId) async {
    _unlocked.add(chapterId);
    await _prefs?.setStringList(_unlockedKey, _unlocked.toList());
    notifyListeners();
  }

  Future<void> unlockEverything() async {
    _unlockAll = true;
    await _prefs?.setBool(_unlockAllKey, true);
    notifyListeners();
  }

  /// Zählt eine vollständig angesehene Werbung. Gibt true zurück, wenn das Kapitel
  /// dadurch freigeschaltet wurde.
  Future<bool> registerAdView(String chapterId) async {
    final views = adViews(chapterId) + 1;
    await _prefs?.setInt('$_adViewPrefix$chapterId', views);
    if (views >= AppConfig.adsRequiredPerChapter) {
      await unlockChapter(chapterId);
      return true;
    }
    notifyListeners();
    return false;
  }
}
