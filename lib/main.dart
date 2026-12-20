import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app.dart';
import 'services/purchase_service.dart';
import 'services/unlock_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UnlockService.instance.load();

  try {
    await MobileAds.instance.initialize();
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
