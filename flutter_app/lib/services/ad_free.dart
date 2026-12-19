import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Google Play product that turns every ad off for good. Create a one-time
/// product with this id in Play Console (Monetize > Products > In-app products).
const String adFreeProductId = 'remove_ads';

enum StoreState { loading, ready, unavailable }

/// The one-time purchase that removes every ad. Sold only inside the parents' area.
abstract class AdFree implements Listenable {
  bool get owned;
  StoreState get state;
  String? get price; // in the buyer's own currency, from Google Play
  bool get busy;
  String? get note; // a short line for the parents' area after a buy or restore
  Future<void> buy();
  Future<void> restore();
}

/// Not on sale. Used in tests and before Play Console is set up.
class AdFreeNotOnSale extends ChangeNotifier implements AdFree {
  AdFreeNotOnSale({this.owned = false});
  @override
  final bool owned;
  @override
  StoreState get state => StoreState.unavailable;
  @override
  String? get price => null;
  @override
  bool get busy => false;
  @override
  String? get note => null;
  @override
  Future<void> buy() async {}
  @override
  Future<void> restore() async {}
}

/// Google Play Billing. Kept on the phone so ads stay off offline, and checked
/// with Google Play whenever it can be reached (a refund brings ads back).
class PlayAdFree extends ChangeNotifier implements AdFree {
  PlayAdFree(this._prefs, {InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance;

  static const _key = 'adFreeOwned';
  final SharedPreferences _prefs;
  final InAppPurchase _iap;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;
  bool _owned = false;
  @override
  StoreState state = StoreState.loading;
  @override
  bool busy = false;
  @override
  String? note;
  @override
  bool get owned => _owned;
  @override
  String? get price => _product?.price;

  Future<void> init() async {
    _owned = _prefs.getBool(_key) ?? false;
    notifyListeners();
    _sub = _iap.purchaseStream.listen(_onPurchases, onError: (Object e) {
      busy = false;
      note = 'Google Play could not finish that. Please try again.';
      notifyListeners();
    });
    await refresh();
  }

  Future<void> refresh() async {
    try {
      if (!await _iap.isAvailable()) {
        state = StoreState.unavailable;
        notifyListeners();
        return;
      }
      final res = await _iap.queryProductDetails({adFreeProductId});
      _product = res.productDetails.isEmpty ? null : res.productDetails.first;
      state = _product == null ? StoreState.unavailable : StoreState.ready;
      if (defaultTargetPlatform == TargetPlatform.android) {
        final past = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
        if (past.error == null) {
          await _setOwned(past.pastPurchases.any((p) => p.productID == adFreeProductId && p.status == PurchaseStatus.purchased));
          for (final p in past.pastPurchases) {
            if (p.pendingCompletePurchase) await _iap.completePurchase(p);
          }
        }
      }
    } catch (e) {
      debugPrint('Store refresh failed: $e');
      state = StoreState.unavailable;
    }
    notifyListeners();
  }

  @override
  Future<void> buy() async {
    final product = _product;
    if (busy || product == null) return;
    busy = true;
    note = null;
    notifyListeners();
    try {
      await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
    } catch (e) {
      busy = false;
      note = 'Google Play could not start the purchase. Please try again.';
      notifyListeners();
    }
  }

  @override
  Future<void> restore() async {
    busy = true;
    note = null;
    notifyListeners();
    try {
      await _iap.restorePurchases();
      await refresh();
      note = _owned ? 'Ads are off on this phone. Thank you.' : 'No ad-free purchase was found for this Google account.';
    } catch (e) {
      note = 'Google Play could not be reached. Please try again online.';
    }
    busy = false;
    notifyListeners();
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (p.productID != adFreeProductId) continue;
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _setOwned(true);
          note = 'Thank you. Ads are now off.';
          busy = false;
        case PurchaseStatus.pending:
          note = 'Waiting for Google Play to confirm the payment.';
        case PurchaseStatus.error:
          note = 'The purchase did not go through.';
          busy = false;
        case PurchaseStatus.canceled:
          note = null;
          busy = false;
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
    notifyListeners();
  }

  Future<void> _setOwned(bool v) async {
    if (_owned == v) return;
    _owned = v;
    await _prefs.setBool(_key, v);
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
