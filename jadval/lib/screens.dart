import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'billing.dart';
import 'level.dart';
import 'theme.dart';
import 'widgets.dart';

void _openShop(BuildContext context) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => const ShopScreen()));

Widget _screenTitle(String text) => ShaderMask(
      shaderCallback: (r) => goldGradient.createShader(r),
      child: Text(text,
          style: const TextStyle(
              fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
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
          body: PalaceBackground(
            child: SafeArea(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: CoinBadge(onPlus: () => _openShop(context)),
                  ),
                ),
                const Spacer(flex: 2),
                ShaderMask(
                  shaderCallback: (r) => goldGradient.createShader(r),
                  child: const Text('جدول کلمات',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                              color: Colors.black87,
                              blurRadius: 14,
                              offset: Offset(0, 5))
                        ],
                      )),
                ),
                const SizedBox(height: 6),
                Text(
                    'مرحله‌های تمام‌شده: ${toFa(appState.done)} از ${toFa(appState.levels.length)}',
                    style: const TextStyle(color: C.sand, fontSize: 15)),
                const Spacer(flex: 3),
                GoldButton(
                  width: 270,
                  icon: Icons.play_arrow_rounded,
                  label: finished
                      ? 'بازی دوباره‌ی مرحله‌ی آخر'
                      : 'ادامه — مرحله‌ی ${toFa(appState.currentLevel)}',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              GameScreen(levelId: appState.currentLevel))),
                ),
                const SizedBox(height: 14),
                GoldButton(
                  width: 270,
                  purple: true,
                  icon: Icons.map_rounded,
                  label: 'نقشه‌ی مرحله‌ها',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LevelsScreen())),
                ),
                const SizedBox(height: 14),
                GoldButton(
                  width: 270,
                  purple: true,
                  icon: Icons.shopping_cart_rounded,
                  label: 'فروشگاه سکه',
                  onTap: () => _openShop(context),
                ),
                if (appState.canClaimDaily) ...[
                  const SizedBox(height: 14),
                  GoldButton(
                    width: 270,
                    icon: Icons.card_giftcard_rounded,
                    label: 'جایزه‌ی روزانه',
                    onTap: () {
                      appState.claimDaily();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              '${toFa(kDailyReward)} سکه جایزه‌ی روزانه گرفتی!')));
                    },
                  ),
                ],
                const SizedBox(height: 34),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// ------------------------- نقشه‌ی مرحله‌ها -------------------------
class LevelsScreen extends StatefulWidget {
  const LevelsScreen({super.key});
  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  static const double _h = 92;
  late final ScrollController _sc = ScrollController(
      initialScrollOffset: math.max(0.0, (appState.done - 2) * _h));

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  double _x(int i) => 0.5 + 0.28 * math.sin(i * 0.85);

  Widget _node(int id, bool open, bool done, bool cur) {
    final List<Color> g = done
        ? const [C.goldLight, C.gold]
        : cur
            ? const [C.amethyst, C.royal]
            : const [Color(0xFF5B4A7A), Color(0xFF3A2D55)];
    return GestureDetector(
      onTap: open
          ? () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => GameScreen(levelId: id)))
          : null,
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: g),
          border: Border.all(color: open ? C.gold : Colors.white24, width: 3),
          boxShadow: [
            BoxShadow(
                color: cur ? C.gold.withAlpha(200) : Colors.black54,
                blurRadius: cur ? 16 : 6,
                offset: const Offset(0, 3)),
          ],
        ),
        child: open
            ? Text(toFa(id),
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: done ? C.ink : Colors.white))
            : const Icon(Icons.lock_rounded, color: Colors.white54, size: 22),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = appState.levels.length;
    return Scaffold(
      body: PalaceBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                RoundGoldButton(
                    icon: Icons.arrow_back, onTap: () => Navigator.maybePop(context)),
                const Spacer(),
                _screenTitle('نقشه‌ی مرحله‌ها'),
                const Spacer(),
                CoinBadge(onPlus: () => _openShop(context)),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                controller: _sc,
                reverse: true,
                itemExtent: _h,
                itemCount: total,
                itemBuilder: (ctx, i) {
                  final id = i + 1;
                  final open = id <= appState.done + 1;
                  final done = id <= appState.done;
                  final cur = id == appState.done + 1;
                  return LayoutBuilder(builder: (_, c) {
                    final w = c.maxWidth;
                    final x = _x(i);
                    return Stack(children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _PathPainter(
                              x, i + 1 < total ? _x(i + 1) : null, i > 0 ? _x(i - 1) : null),
                        ),
                      ),
                      Positioned(
                          left: x * w - 28,
                          top: _h / 2 - 28,
                          child: _node(id, open, done, cur)),
                    ]);
                  });
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  final double x;
  final double? up;
  final double? down;
  _PathPainter(this.x, this.up, this.down);

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(x * s.width, s.height / 2);
    final under = Paint()
      ..color = C.purpleDeep.withAlpha(200)
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = C.gold.withAlpha(220)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    if (up != null) {
      final end = Offset((x + up!) / 2 * s.width, 0);
      canvas.drawLine(center, end, under);
      canvas.drawLine(center, end, line);
    }
    if (down != null) {
      final end = Offset((x + down!) / 2 * s.width, s.height);
      canvas.drawLine(center, end, under);
      canvas.drawLine(center, end, line);
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) =>
      old.x != x || old.up != up || old.down != down;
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
        content: Text(
            ok ? '${toFa(p.coins)} سکه به حسابت اضافه شد' : 'خرید انجام نشد')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PalaceBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                RoundGoldButton(
                    icon: Icons.arrow_back, onTap: () => Navigator.maybePop(context)),
                const Spacer(),
                _screenTitle('فروشگاه سکه'),
                const Spacer(),
                const CoinBadge(),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                children: [
                  for (int k = 0; k < kPacks.length; k++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: OrnateFrame(
                        child: Row(children: [
                          SizedBox(
                            width: 74,
                            height: 54,
                            child: Stack(children: [
                              for (int j = 0; j <= k; j++)
                                Positioned(
                                    left: j * 12.0,
                                    top: (j % 2) * 8.0,
                                    child: const CoinIcon(size: 34)),
                            ]),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${toFa(kPacks[k].coins)} سکه',
                                      style: const TextStyle(
                                          color: C.goldLight,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900)),
                                  Text('${toFa(kPacks[k].toman)} تومان',
                                      style: const TextStyle(
                                          color: C.sand, fontSize: 15)),
                                ]),
                          ),
                          GoldButton(
                              label: 'خرید',
                              onTap: busy ? null : () => _buy(kPacks[k])),
                        ]),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                        'نمایش یک حرف ${toFa(kCostLetter)} سکه و نمایش یک کلمه ${toFa(kCostWord)} سکه هزینه دارد.\nبا حل هر مرحله‌ی تازه ${toFa(kLevelReward)} سکه‌ی رایگان می‌گیری.',
                        style: const TextStyle(color: C.sand, height: 1.6)),
                  ),
                ],
              ),
            ),
          ]),
        ),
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

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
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
  int hintsUsed = 0;
  bool _won = false;
  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420));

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

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  WordEntry? get curWord {
    if (sel < 0) return null;
    final a = acrossOf[sel], d = downOf[sel];
    return acrossMode ? (a ?? d) : (d ?? a);
  }

  // ----- منطق بازی (بدون تغییر نسبت به نسخه‌ی قبل) -----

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
    HapticFeedback.selectionClick();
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
    if (wrong.isNotEmpty) {
      _shake.forward(from: 0);
      HapticFeedback.mediumImpact();
    }
    final msg =
        wrong.isEmpty ? 'تا اینجا همه‌چیز درسته 👌' : 'خونه‌های قرمز اشتباهن';
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 1)));
  }

  void _noCoins() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: OrnateFrame(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CoinIcon(size: 48),
            const SizedBox(height: 10),
            const Text('سکه‌ات کافی نیست',
                style: TextStyle(
                    color: C.goldLight, fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('می‌خوای سکه بخری؟', style: TextStyle(color: C.sand)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              GoldButton(
                  label: 'نه',
                  purple: true,
                  onTap: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              GoldButton(
                  label: 'فروشگاه',
                  onTap: () {
                    Navigator.pop(context);
                    _openShop(context);
                  }),
            ]),
          ]),
        ),
      ),
    );
  }

  void _hintLetter() {
    if (sel < 0 || cur[sel] == sol[sel]) return;
    if (!appState.spend(kCostLetter)) {
      _noCoins();
      return;
    }
    hintsUsed++;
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
    hintsUsed++;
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
    if (_won) return;
    for (int i = 0; i < sol.length; i++) {
      if (sol[i] != null && cur[i] != sol[i]) return;
    }
    _won = true;
    final reward = appState.completeLevel(widget.levelId);
    final hasNext = widget.levelId < appState.levels.length;
    final stars = hintsUsed == 0 ? 3 : (hintsUsed <= 2 ? 2 : 1);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => WinDialog(
        stars: stars,
        reward: reward ? kLevelReward : 0,
        hasNext: hasNext,
        onHome: () => Navigator.pop(context),
        onNext: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => GameScreen(levelId: widget.levelId + 1))),
      ),
    );
  }

  // ----- ظاهر -----

  Set<int> _solvedCells() {
    final s = <int>{};
    for (final w in level.words) {
      final cs = w.cells(level.cols);
      if (cs.every((i) => cur[i] == sol[i])) s.addAll(cs);
    }
    return s;
  }

  double _progress() {
    int total = 0, ok = 0;
    for (int i = 0; i < sol.length; i++) {
      if (sol[i] == null) continue;
      total++;
      if (cur[i] == sol[i]) ok++;
    }
    return total == 0 ? 0.0 : ok / total;
  }

  Widget _grid(double size) {
    final hl = curWord?.cells(level.cols).toSet() ?? <int>{};
    final solved = _solvedCells();
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (int r = 0; r < level.rows; r++)
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (int c = 0; c < level.cols; c++)
            _cell(r * level.cols + c, size, hl, solved),
        ]),
    ]);
  }

  Widget _cell(int i, double size, Set<int> hl, Set<int> solved) {
    if (sol[i] == null) return SizedBox(width: size, height: size);
    final isSel = i == sel;
    final isLocked = locked.contains(i);
    final List<Color> g;
    if (wrong.contains(i)) {
      g = const [Color(0xFFFFB3BF), Color(0xFFFF7A90)];
    } else if (isSel) {
      g = const [C.goldLight, C.gold];
    } else if (solved.contains(i)) {
      g = const [Color(0xFFB8F3EA), Color(0xFF5FD6C6)];
    } else if (hl.contains(i)) {
      g = const [Color(0xFFEBDDFF), Color(0xFFC9ABF5)];
    } else {
      g = const [Color(0xFFFFF8E6), Color(0xFFEFD9A8)];
    }
    return GestureDetector(
      onTap: () => _tap(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: size - 3,
        height: size - 3,
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.16),
          gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: g),
          border: Border.all(
              color: isLocked ? C.gold : C.goldDark.withAlpha(200),
              width: (isLocked || isSel) ? 2.2 : 1.0),
          boxShadow: [
            BoxShadow(
                color: isSel ? C.gold.withAlpha(190) : Colors.black38,
                blurRadius: isSel ? 10.0 : 3.0,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Stack(children: [
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Text(cur[i],
                  key: ValueKey('${i}_${cur[i]}'),
                  style: TextStyle(
                      fontSize: size * 0.52,
                      fontWeight: FontWeight.w800,
                      color: C.ink)),
            ),
          ),
          if (numAt.containsKey(i))
            PositionedDirectional(
              top: 1,
              start: 3,
              child: Text(toFa(numAt[i]!),
                  style: TextStyle(
                      fontSize: math.max(8.0, size * 0.24),
                      color: C.ink.withAlpha(170))),
            ),
        ]),
      ),
    );
  }

  Widget _key(Widget child, VoidCallback onTap, {int flex = 1, bool accent = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: accent
                    ? const [C.amethyst, C.royal]
                    : const [Color(0xFFFFF8E6), Color(0xFFE9D3A0)],
              ),
              border: Border.all(color: C.goldDark, width: 1),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 2, offset: Offset(0, 2))
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onTap,
              child: SizedBox(height: 42, child: Center(child: child)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _keyboard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (int r = 0; r < kRows.length; r++)
          Row(children: [
            for (final ch in kRows[r])
              _key(
                  Text(ch,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w700, color: C.ink)),
                  () => _type(ch)),
            if (r == 2)
              _key(const Icon(Icons.backspace_outlined, size: 20, color: Colors.white),
                  _back,
                  accent: true),
          ]),
        Row(children: [
          const Spacer(flex: 4),
          _key(
              const Text('آ',
                  style: TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700, color: C.ink)),
              () => _type('آ'),
              flex: 3),
          const Spacer(flex: 4),
        ]),
      ]),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap, {int? cost}) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      RoundGoldButton(icon: icon, onTap: onTap, size: 46),
      const SizedBox(height: 3),
      Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label,
            style: const TextStyle(
                color: C.sand, fontSize: 12, fontWeight: FontWeight.w700)),
        if (cost != null) ...[
          const SizedBox(width: 4),
          const CoinIcon(size: 13),
          const SizedBox(width: 2),
          Text(toFa(cost),
              style: const TextStyle(color: C.goldLight, fontSize: 12)),
        ],
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final w = curWord;
    return Scaffold(
      body: PalaceBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(children: [
                RoundGoldButton(
                    icon: Icons.arrow_back, onTap: () => Navigator.maybePop(context)),
                const Spacer(),
                OrnateFrame(
                  radius: 14,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                  child: Text('مرحله ${toFa(widget.levelId)}',
                      style: const TextStyle(
                          color: C.goldLight,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                ),
                const Spacer(),
                CoinBadge(onPlus: () => _openShop(context)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: goldGradient,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress(),
                    minHeight: 9,
                    backgroundColor: C.purpleDeep,
                    color: C.turquoise,
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(builder: (_, c) {
                final size = math.max(
                    14.0,
                    math.min(
                        52.0,
                        math.min((c.maxWidth - 44) / level.cols,
                            (c.maxHeight - 44) / level.rows)));
                return Center(
                  child: AnimatedBuilder(
                    animation: _shake,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(
                          math.sin(_shake.value * math.pi * 8) *
                              8 *
                              (1 - _shake.value),
                          0),
                      child: child,
                    ),
                    child: OrnateFrame(
                      radius: 18,
                      padding: const EdgeInsets.all(8),
                      child: _grid(size),
                    ),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: C.purpleDeep.withAlpha(215),
                  border: Border.all(color: C.gold, width: 1.5),
                ),
                child: Text(
                  w == null
                      ? ''
                      : '${toFa(w.n)}. ${w.across ? 'افقی' : 'عمودی'} (${toFa(w.answer.length)} حرف): ${w.clue}',
                  style: const TextStyle(color: C.sand, fontSize: 16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _action(Icons.fact_check_rounded, 'بررسی', _check),
                _action(Icons.lightbulb_rounded, 'حرف', _hintLetter,
                    cost: kCostLetter),
                _action(Icons.auto_awesome_rounded, 'کلمه', _hintWord,
                    cost: kCostWord),
              ]),
            ),
            _keyboard(),
            const SizedBox(height: 4),
          ]),
        ),
      ),
    );
  }
}
