import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app.dart';
import 'services/consent_service.dart';
import 'services/purchase_service.dart';
import 'services/unlock_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UnlockService.instance.load();

  // Einwilligung vor dem ersten Laden von Werbung (nur dort, wo vorgeschrieben).
  try {
    await ConsentService.instance.gatherConsent();
  } catch (error) {
    debugPrint('Einwilligung konnte nicht abgefragt werden: $error');
  }

  try {
    await MobileAds.instance.initialize();
    // Zielgruppe 16+: Werbung nur bis zur Altersfreigabe PG.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
  } catch (error) {
    debugPrint('AdMob konnte nicht initialisiert werden: $error');
  }

  try {
    await PurchaseService.instance.init();
  } catch (error) {
    debugPrint('Store nicht verfügbar: $error');
  }

  runApp(const MatheJeopardyApp());
}
