import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_poolakey/flutter_poolakey.dart';

/// کلید RSA را از پنل توسعه‌دهنده‌ی بازار بردار و اینجا بگذار.
const String kRsaKey = 'PUT_YOUR_BAZAAR_RSA_KEY_HERE';

/// برای ساخت APK تستی: --dart-define=FAKE_PURCHASE=true (خرید تستی بدون بازار)
const bool kFakePurchase = bool.fromEnvironment('FAKE_PURCHASE');

class CoinPack {
  final String productId; // باید با شناسه‌ی محصول در پنل بازار یکی باشد
  final int coins;
  final int toman;
  const CoinPack(this.productId, this.coins, this.toman);
}

const List<CoinPack> kPacks = [
  CoinPack('coins_50', 50, 2500),
  CoinPack('coins_150', 150, 6000),
  CoinPack('coins_400', 400, 12000),
];

class Billing {
  static bool _connected = false;

  static Future<bool> _connect() async {
    if (_connected) return true;
    final c = Completer<bool>();
    await FlutterPoolakey.connect(
      kRsaKey,
      onSucceed: () {
        _connected = true;
        if (!c.isCompleted) c.complete(true);
      },
      onFailed: () {
        if (!c.isCompleted) c.complete(false);
      },
      onDisconnected: () {
        _connected = false;
      },
    );
    return c.future.timeout(const Duration(seconds: 10), onTimeout: () => false);
  }

  /// true یعنی خرید موفق بود و باید سکه اضافه شود.
  static Future<bool> buy(CoinPack pack) async {
    // در حالت دیباگ یا با FAKE_PURCHASE خرید تستی (بدون بازار) انجام می‌شود.
    if (kDebugMode || kFakePurchase) {
      await Future.delayed(const Duration(milliseconds: 400));
      return true;
    }
    try {
      if (!await _connect()) return false;
      final info = await FlutterPoolakey.purchase(pack.productId);
      // محصول مصرفی است؛ باید مصرف شود تا دوباره قابل خرید باشد.
      await FlutterPoolakey.consume(info.purchaseToken);
      return true;
    } catch (e) {
      debugPrint('purchase failed: $e');
      return false;
    }
  }
}
