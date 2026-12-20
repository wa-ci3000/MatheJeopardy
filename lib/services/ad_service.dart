import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/app_config.dart';

enum AdOutcome { rewarded, notEarned, unavailable }

/// Zeigt Belohnungs-Werbung (Rewarded Ads) an.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  Future<AdOutcome> showRewardedAd() {
    final completer = Completer<AdOutcome>();

    RewardedAd.load(
      adUnitId: AppConfig.rewardedAdUnitId,
      request: AdRequest(nonPersonalizedAds: true),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          var rewarded = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (dismissedAd) {
              dismissedAd.dispose();
              if (!completer.isCompleted) {
                completer.complete(
                  rewarded ? AdOutcome.rewarded : AdOutcome.notEarned,
                );
              }
            },
            onAdFailedToShowFullScreenContent: (failedAd, error) {
              failedAd.dispose();
              if (!completer.isCompleted) {
                completer.complete(AdOutcome.unavailable);
              }
            },
          );
          ad.show(
            onUserEarnedReward: (shownAd, reward) {
              rewarded = true;
            },
          );
        },
        onAdFailedToLoad: (error) {
          if (!completer.isCompleted) {
            completer.complete(AdOutcome.unavailable);
          }
        },
      ),
    );

    return completer.future;
  }
}
