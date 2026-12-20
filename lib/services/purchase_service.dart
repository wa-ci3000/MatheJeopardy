import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../config/app_config.dart';
import 'unlock_service.dart';

/// Kapitel-Käufe über Google Play bzw. den App Store.
class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  final Map<String, ProductDetails> _products = {};
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  bool _available = false;

  String? lastError;

  bool get isAvailable => _available;

  Future<void> init() async {
    _available = await _iap.isAvailable();
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdates,
      onError: (Object error) {
        lastError = error.toString();
      },
    );
  }

  Future<void> loadProducts(Set<String> productIds) async {
    if (!_available) return;
    final response = await _iap.queryProductDetails(productIds);
    for (final product in response.productDetails) {
      _products[product.id] = product;
    }
    final error = response.error;
    if (error != null) {
      lastError = error.message;
    }
  }

  ProductDetails? productFor(String productId) => _products[productId];

  Future<bool> buy(String productId) async {
    final product = _products[productId];
    if (product == null) {
      lastError = 'Dieses Produkt ist im Store gerade nicht verfügbar.';
      return false;
    }
    return _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
  }

  Future<void> restore() => _iap.restorePurchases();

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> updates) async {
    for (final purchase in updates) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _grant(purchase.productID);
          break;
        case PurchaseStatus.error:
          lastError = purchase.error?.message ?? 'Der Kauf ist fehlgeschlagen.';
          break;
        case PurchaseStatus.pending:
        case PurchaseStatus.canceled:
          break;
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _grant(String productId) async {
    final unlock = UnlockService.instance;
    if (productId == AppConfig.productUnlockAll) {
      await unlock.unlockEverything();
      return;
    }
    if (productId.startsWith(AppConfig.productPrefix)) {
      await unlock.unlockChapter(
        productId.substring(AppConfig.productPrefix.length),
      );
    }
  }
}
