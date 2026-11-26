import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'level.dart';

const int kStartCoins = 30;
const int kLevelReward = 10;
const int kDailyReward = 5;
const int kCostLetter = 3;
const int kCostWord = 8;

class AppState extends ChangeNotifier {
  List<Level> levels = [];
  int coins = kStartCoins;
  int done = 0; // تعداد مرحله‌های تمام‌شده
  String lastDaily = '';
  late SharedPreferences _p;

  Future<void> load() async {
    levels = await loadLevels();
    _p = await SharedPreferences.getInstance();
    coins = _p.getInt('coins') ?? kStartCoins;
    done = _p.getInt('done') ?? 0;
    lastDaily = _p.getString('daily') ?? '';
  }

  void _save() {
    _p.setInt('coins', coins);
    _p.setInt('done', done);
    _p.setString('daily', lastDaily);
  }

  int get currentLevel => done + 1 > levels.length ? levels.length : done + 1;

  bool spend(int n) {
    if (coins < n) return false;
    coins -= n;
    _save();
    notifyListeners();
    return true;
  }

  void add(int n) {
    coins += n;
    _save();
    notifyListeners();
  }

  /// جایزه فقط بار اول تمام کردن مرحله داده می‌شود.
  bool completeLevel(int id) {
    if (id == done + 1) {
      done++;
      coins += kLevelReward;
      _save();
      notifyListeners();
      return true;
    }
    return false;
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);
  bool get canClaimDaily => lastDaily != _today();

  void claimDaily() {
    if (!canClaimDaily) return;
    lastDaily = _today();
    coins += kDailyReward;
    _save();
    notifyListeners();
  }
}

final AppState appState = AppState();

String toFa(Object n) {
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return n.toString().replaceAllMapped(
      RegExp(r'\d'), (m) => fa[int.parse(m.group(0)!)]);
}
