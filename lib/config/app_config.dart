import 'package:flutter/foundation.dart';

/// Zentrale Konfiguration. Alles, was im Store oder bei AdMob angelegt werden muss, steht hier.
class AppConfig {
  AppConfig._();

  /// Dieses Kapitel ist immer kostenlos.
  static const String freeChapterId = 'ch01_ganzrationale_funktionen';

  /// Anzahl der Werbungen, die für ein Kapitel angesehen werden müssen.
  static const int adsRequiredPerChapter = 5;

  /// Debug-Builds (flutter build apk --debug) schalten alle Inhalte frei.
  /// Release-Builds sperren alles außer dem kostenlosen Kapitel.
  static bool get unlockAllContent =>
      kDebugMode || const bool.fromEnvironment('UNLOCK_ALL');

  /// Präfix aller Kauf-Produkt-IDs. Die IDs müssen im Play Store und in App Store Connect
  /// als Nicht-Verbrauchsprodukte (Non-consumable) mit exakt diesem Namen angelegt werden.
  static const String productPrefix = 'unlock_';

  static String productIdForChapter(String chapterId) => '$productPrefix$chapterId';

  /// Kauf aller Kapitel auf einmal.
  static const String productUnlockAll = 'unlock_alle_kapitel';

  // AdMob-Belohnungs-Anzeigen. Ohne --dart-define werden Googles Test-IDs verwendet.
  // Für den Store-Release: --dart-define=ADMOB_REWARDED_ANDROID=... bzw. ADMOB_REWARDED_IOS=...
  static const String _androidRewardedFromEnv =
      String.fromEnvironment('ADMOB_REWARDED_ANDROID');
  static const String _iosRewardedFromEnv =
      String.fromEnvironment('ADMOB_REWARDED_IOS');

  static const String _testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _testRewardedIos =
      'ca-app-pub-3940256099942544/1712485313';

  static String get rewardedAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _iosRewardedFromEnv.isNotEmpty ? _iosRewardedFromEnv : _testRewardedIos;
    }
    return _androidRewardedFromEnv.isNotEmpty
        ? _androidRewardedFromEnv
        : _testRewardedAndroid;
  }
}
