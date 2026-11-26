import 'dart:math';
import 'package:flutter/material.dart';
import 'app_state.dart';
import 'billing.dart';
import 'level.dart';

Widget coinChip() => AnimatedBuilder(
      animation: appState,
      builder: (_, __) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.amber.shade100, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.monetization_on, color: Colors.amber, size: 20),
          const SizedBox(width: 6),
          Text(toFa(appState.coins),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ),
    );

/// ------------------------- خانه -------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final finished = appState.done >= appState.levels.length;
        return Scaffold(
          appBar: AppBar(actions: [coinChip()]),
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('جدول کلمات',
                  style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('مرحله‌های تمام‌شده: ${toFa(appState.done)} از ${toFa(appState.levels.length)}'),
              const SizedBox(height: 32),
              SizedBox(
                width: 240,
                child: FilledButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => GameScreen(levelId: appState.currentLevel))),
                  child: Text(finished
                      ? 'بازی دوباره‌ی مرحله‌ی آخر'
                      : 'ادامه — مرحله‌ی ${toFa(appState.currentLevel)}'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 240,
                child: OutlinedButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LevelsScreen())),
                  child: const Text('انتخاب مرحله'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 240,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ShopScreen())),
                  icon: const Icon(Icons.monetization_on, color: Colors.amber),
                  label: const Text('فروشگاه سکه'),
                ),
              ),
              if (appState.canClaimDaily) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: 240,
                  child: FilledButton.tonal(
                    onPressed: () {
                      appState.claimDaily();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${toFa(kDailyReward)} سکه جایزه‌ی روزانه گرفتی!')));
                    },
                    child: const Text('جایزه‌ی روزانه'),
                  ),
                ),
              ],
            ]),
          ),
        );
      },
    );
  }
}

/// ------------------------- انتخاب مرحله -------------------------
class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final total = appState.levels.length;
    return Scaffold(
      appBar: AppBar(title: const Text('انتخاب مرحله'), actions: [coinChip()]),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5, mainAxisSpacing: 8, crossAxisSpacing: 8),
        itemCount: total,
        itemBuilder: (context, i) {
          final id = i + 1;
          final open = id <= appState.done + 1;
          final done = id <= appState.done;
          return InkWell(
            onTap: open
                ? () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => GameScreen(levelId: id)))
                : null,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done
                    ? Colors.green.shade200
                    : open
                        ? Colors.teal.shade100
                        : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
              child: open
                  ? Text(toFa(id), style: const TextStyle(fontWeight: FontWeight.bold))
                  : const Icon(Icons.lock, size: 18, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }
}

/// ------------------------- فروشگاه -------------------------
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  bool busy = false;

  Future<void> _buy(CoinPack p) async {
    setState(() => busy = true);
    final ok = await Billing.buy(p);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) appState.add(p.coins);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? '${toFa(p.coins)} سکه به حسابت اضافه شد' : 'خرید انجام نشد')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فروشگاه سکه'), actions: [coinChip()]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final p in kPacks)
            Card(
              child: ListTile(
                leading: const Icon(Icons.monetization_on, color: Colors.amber, size: 36),
                title: Text('${toFa(p.coins)} سکه',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${toFa(p.toman)} تومان'),
                trailing: FilledButton(
                    onPressed: busy ? null : () => _buy(p), child: const Text('خرید')),
              ),
            ),
          const SizedBox(height: 12),
          Text(
              'هزینه‌ها: نمایش یک حرف ${toFa(kCostLetter)} سکه، نمایش یک کلمه ${toFa(kCostWord)} سکه.\nبا تمام کردن هر مرحله ${toFa(kLevelReward)} سکه‌ی رایگان می‌گیری.',
              style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

/// ------------------------- بازی -------------------------
class GameScreen extends StatefulWidget {
  final int levelId;
  const GameScreen({super.key, required this.levelId});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late Level level;
  late List<String?> sol;
  late List<String> cur;
  late List<WordEntry?> acrossOf;
  late List<WordEntry?> downOf;
  final Map<int, int> numAt = {};
  final Set<int> wrong = {};
  final Set<int> locked = {};
  int sel = -1;
  bool acrossMode = true;

  static const List<List<String>> kRows = [
    ['ض', 'ص', 'ث', 'ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح', 'ج'],
    ['ش', 'س', 'ی', 'ب', 'ل', 'ا', 'ت', 'ن', 'م', 'ک', 'گ'],
    ['ظ', 'ط', 'ز', 'ر', 'ذ', 'د', 'پ', 'و', 'چ', 'ژ'],
  ];

  @override
  void initState() {
    super.initState();
    level = appState.levels[widget.levelId - 1];
    final n = level.rows * level.cols;
    sol = List<String?>.filled(n, null);
    cur = List<String>.filled(n, '');
    acrossOf = List<WordEntry?>.filled(n, null);
    downOf = List<WordEntry?>.filled(n, null);
    for (final w in level.words) {
      final cs = w.cells(level.cols);
      numAt[cs.first] = w.n;
      for (int i = 0; i < cs.length; i++) {
        sol[cs[i]] = w.answer[i];
        if (w.across) {
          acrossOf[cs[i]] = w;
        } else {
          downOf[cs[i]] = w;
        }
      }
    }
    final first = level.words.first;
    sel = first.cells(level.cols).first;
    acrossMode = first.across;
  }

  WordEntry? get curWord {
    if (sel < 0) return null;
    final a = acrossOf[sel], d = downOf[sel];
    return acrossMode ? (a ?? d) : (d ?? a);
  }

  void _tap(int i) {
    if (sol[i] == null) return;
    setState(() {
      if (i == sel) {
        if (acrossOf[i] != null && downOf[i] != null) acrossMode = !acrossMode;
      } else {
        sel = i;
        if (acrossMode && acrossOf[i] == null) acrossMode = false;
        if (!acrossMode && downOf[i] == null) acrossMode = true;
      }
    });
  }

  void _type(String ch) {
    final w = curWord;
    if (w == null) return;
    setState(() {
      if (!locked.contains(sel)) {
        cur[sel] = ch;
        wrong.remove(sel);
      }
      final cs = w.cells(level.cols);
      final idx = cs.indexOf(sel);
      if (idx < cs.length - 1) sel = cs[idx + 1];
    });
    _checkWin();
  }

  void _back() {
    final w = curWord;
    if (w == null) return;
    setState(() {
      if (cur[sel].isNotEmpty && !locked.contains(sel)) {
        cur[sel] = '';
        wrong.remove(sel);
        return;
      }
      final cs = w.cells(level.cols);
      final idx = cs.indexOf(sel);
      if (idx > 0) {
        sel = cs[idx - 1];
        if (!locked.contains(sel)) {
          cur[sel] = '';
          wrong.remove(sel);
        }
      }
    });
  }

  void _check() {
    setState(() {
      wrong.clear();
      for (int i = 0; i < sol.length; i++) {
        if (sol[i] != null && cur[i].isNotEmpty && cur[i] != sol[i]) wrong.add(i);
      }
    });
    final msg = wrong.isEmpty ? 'تا اینجا همه‌چیز درسته 👌' : 'خونه‌های قرمز اشتباهن';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 1)));
  }

  void _noCoins() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('سکه‌ات کافی نیست'),
        content: const Text('می‌خوای سکه بخری؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('نه')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const ShopScreen()));
            },
            child: const Text('فروشگاه'),
          ),
        ],
      ),
    );
  }

  void _hintLetter() {
    if (sel < 0 || cur[sel] == sol[sel]) return;
    if (!appState.spend(kCostLetter)) {
      _noCoins();
      return;
    }
    setState(() {
      cur[sel] = sol[sel]!;
      locked.add(sel);
      wrong.remove(sel);
    });
    _checkWin();
  }

  void _hintWord() {
    final w = curWord;
    if (w == null) return;
    final cs = w.cells(level.cols);
    if (cs.every((i) => cur[i] == sol[i])) return;
    if (!appState.spend(kCostWord)) {
      _noCoins();
      return;
    }
    setState(() {
      for (final i in cs) {
        cur[i] = sol[i]!;
        locked.add(i);
        wrong.remove(i);
      }
    });
    _checkWin();
  }

  void _checkWin() {
    for (int i = 0; i < sol.length; i++) {
      if (sol[i] != null && cur[i] != sol[i]) return;
    }
    final reward = appState.completeLevel(widget.levelId);
    final hasNext = widget.levelId < appState.levels.length;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('آفرین! 🎉'),
        content: Text(reward
            ? 'مرحله حل شد و ${toFa(kLevelReward)} سکه گرفتی.'
            : 'مرحله حل شد.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('خانه'),
          ),
          if (hasNext)
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => GameScreen(levelId: widget.levelId + 1)));
              },
              child: const Text('مرحله‌ی بعد'),
            ),
        ],
      ),
    );
  }

  Widget _grid(double maxW, double maxH) {
    final size = min(52.0, min(maxW / level.cols, maxH / level.rows));
    final hl = curWord?.cells(level.cols).toSet() ?? <int>{};
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < level.rows; r++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int c = 0; c < level.cols; c++)
                _cell(r * level.cols + c, size, hl),
            ],
          ),
      ],
    );
  }

  Widget _cell(int i, double size, Set<int> hl) {
    if (sol[i] == null) return SizedBox(width: size, height: size);
    Color bg = Colors.white;
    if (hl.contains(i)) bg = Colors.lightBlue.shade100;
    if (i == sel) bg = Colors.amber.shade300;
    if (wrong.contains(i)) bg = Colors.red.shade200;
    if (locked.contains(i) && i != sel) bg = Colors.green.shade100;
    return GestureDetector(
      onTap: () => _tap(i),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: bg, border: Border.all(color: Colors.black54, width: 1)),
        child: Stack(children: [
          Center(
              child: Text(cur[i],
                  style: TextStyle(fontSize: size * 0.55, fontWeight: FontWeight.bold))),
          if (numAt.containsKey(i))
            PositionedDirectional(
              top: 1,
              start: 2,
              child: Text(toFa(numAt[i]!),
                  style: TextStyle(fontSize: max(8, size * 0.24), color: Colors.black54)),
            ),
        ]),
      ),
    );
  }

  Widget _key(Widget child, VoidCallback onTap, {Color? color}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Material(
            color: color ?? Colors.grey.shade200,
            borderRadius: BorderRadius.circular(6),
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: onTap,
              child: SizedBox(height: 42, child: Center(child: child)),
            ),
          ),
        ),
      );

  Widget _keyboard() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (int r = 0; r < kRows.length; r++)
        Row(children: [
          for (final ch in kRows[r])
            _key(Text(ch, style: const TextStyle(fontSize: 18)), () => _type(ch)),
          if (r == 2)
            _key(const Icon(Icons.backspace_outlined, size: 20), _back,
                color: Colors.orange.shade100),
        ]),
      Row(children: [
        _key(const Text('آ', style: TextStyle(fontSize: 18)), () => _type('آ')),
        _key(const Text('ئ', style: TextStyle(fontSize: 18)), () => _type('ئ')),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final w = curWord;
    return Scaffold(
      appBar: AppBar(title: Text('مرحله ${toFa(widget.levelId)}'), actions: [coinChip()]),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: LayoutBuilder(
              builder: (_, c) => Center(child: _grid(c.maxWidth - 16, c.maxHeight - 8)),
            ),
          ),
          Container(
            width: double.infinity,
            color: Colors.teal.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              w == null
                  ? ''
                  : '${toFa(w.n)} ${w.across ? 'افقی' : 'عمودی'} (${toFa(w.answer.length)} حرف): ${w.clue}',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(children: [
              Expanded(
                  child: TextButton.icon(
                      onPressed: _check,
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('بررسی'))),
              Expanded(
                  child: TextButton.icon(
                      onPressed: _hintLetter,
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text('حرف (${toFa(kCostLetter)})'))),
              Expanded(
                  child: TextButton.icon(
                      onPressed: _hintWord,
                      icon: const Icon(Icons.auto_awesome),
                      label: Text('کلمه (${toFa(kCostWord)})'))),
            ]),
          ),
          _keyboard(),
          const SizedBox(height: 4),
        ]),
      ),
    );
  }
}
