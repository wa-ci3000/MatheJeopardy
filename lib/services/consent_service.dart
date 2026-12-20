import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Einwilligung über das Google-Formular (User Messaging Platform).
/// Das Formular erscheint nur dort, wo es vorgeschrieben ist (z. B. EWR, UK, Schweiz).
class ConsentService {
  ConsentService._();
  static final ConsentService instance = ConsentService._();

  Future<void> gatherConsent() {
    final completer = Completer<void>();

    void finish() {
      if (!completer.isCompleted) completer.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((formError) => finish());
      },
      (formError) => finish(),
    );

    return completer.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {},
    );
  }

  /// Öffnet die Datenschutz-Einstellungen, damit Nutzer ihre Einwilligung ändern können.
  void showPrivacyOptions() {
    ConsentForm.showPrivacyOptionsForm((formError) {});
  }
}
