import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/content.dart';
import '../services/ad_service.dart';
import '../services/purchase_service.dart';
import '../services/unlock_service.dart';
import '../theme/app_theme.dart';

Future<void> showUnlockSheet(BuildContext context, Chapter chapter) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => UnlockSheet(chapter: chapter),
  );
}

/// Bietet zwei Wege zur Freischaltung: einmal kaufen oder 5 Werbungen ansehen.
class UnlockSheet extends StatefulWidget {
  const UnlockSheet({super.key, required this.chapter});

  final Chapter chapter;

  @override
  State<UnlockSheet> createState() => _UnlockSheetState();
}

class _UnlockSheetState extends State<UnlockSheet> {
  bool _busy = false;
  String? _message;

  String get _chapterProduct =>
      AppConfig.productIdForChapter(widget.chapter.id);

  Future<void> _buy(String productId) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final started = await PurchaseService.instance.buy(productId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = started
          ? 'Der Kauf wird bearbeitet …'
          : (PurchaseService.instance.lastError ?? 'Kauf gerade nicht möglich.');
    });
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    await PurchaseService.instance.restore();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message =
          'Käufe werden geprüft. Freigeschaltete Kapitel erscheinen automatisch.';
    });
  }

  Future<void> _watchAd() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final outcome = await AdService.instance.showRewardedAd();
    if (!mounted) return;

    String? message;
    switch (outcome) {
      case AdOutcome.rewarded:
        {
          final unlocked = await UnlockService.instance
              .registerAdView(widget.chapter.id);
          if (!mounted) return;
          message = unlocked
              ? 'Geschafft! Das Kapitel ist jetzt freigeschaltet.'
              : 'Danke! Noch ${_remainingAds()} Werbung(en) bis zur Freischaltung.';
          break;
        }
      case AdOutcome.notEarned:
        message =
            'Die Werbung muss bis zum Ende angesehen werden, damit sie zählt.';
        break;
      case AdOutcome.unavailable:
        message =
            'Gerade ist keine Werbung verfügbar. Bitte versuche es später noch einmal.';
        break;
    }
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  int _remainingAds() {
    final remaining = AppConfig.adsRequiredPerChapter -
        UnlockService.instance.adViews(widget.chapter.id);
    return remaining < 0 ? 0 : remaining;
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;
    return ListenableBuilder(
      listenable: UnlockService.instance,
      builder: (context, child) {
        final unlock = UnlockService.instance;
        final unlocked = unlock.isUnlocked(chapter.id);
        final views = unlock.adViews(chapter.id);
        final needed = AppConfig.adsRequiredPerChapter;
        final progress = views >= needed ? 1.0 : views / needed;

        final chapterProduct = PurchaseService.instance.productFor(_chapterProduct);
        final allProduct =
            PurchaseService.instance.productFor(AppConfig.productUnlockAll);

        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    unlocked
                        ? 'Freigeschaltet ✅'
                        : 'Kapitel ${chapter.number} freischalten 🔓',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chapter.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 18),
                  if (unlocked)
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text("Los geht's!"),
                    )
                  else ...[
                    _OptionCard(
                      title: 'Einmal kaufen',
                      body: 'Dauerhaft freigeschaltet, ganz ohne Werbung.',
                      child: ElevatedButton(
                        onPressed: _busy || chapterProduct == null
                            ? null
                            : () => _buy(_chapterProduct),
                        child: Text(
                          chapterProduct == null
                              ? 'Derzeit nicht verfügbar'
                              : 'Kaufen · ${chapterProduct.price}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _OptionCard(
                      title: 'Werbung schauen',
                      body:
                          'Sieh dir $needed kurze Werbungen bis zum Ende an. Dann ist das Kapitel frei.',
                      extra: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: Colors.white12,
                            color: AppColors.accent,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$views von $needed Werbungen',
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _busy ? null : _watchAd,
                        icon: const Icon(Icons.play_circle_fill),
                        label: Text('Werbung schauen ($views/$needed)'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy || allProduct == null
                          ? null
                          : () => _buy(AppConfig.productUnlockAll),
                      child: Text(
                        allProduct == null
                            ? 'Alle Kapitel: derzeit nicht verfügbar'
                            : 'Alle Kapitel freischalten · ${allProduct.price}',
                        style: const TextStyle(color: AppColors.accent),
                      ),
                    ),
                  ],
                  if (_busy) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(color: AppColors.accent),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy ? null : _restore,
                    child: const Text(
                      'Käufe wiederherstellen',
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.body,
    required this.child,
    this.extra,
  });

  final String title;
  final String body;
  final Widget child;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(color: Colors.white70)),
          if (extra != null) ...[
            const SizedBox(height: 10),
            extra!,
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
