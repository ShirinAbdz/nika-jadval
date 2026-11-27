import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'theme.dart';

// ====================== پس‌زمینه‌ی قصر و باغ ======================

class PalaceBackground extends StatefulWidget {
  final Widget child;
  const PalaceBackground({super.key, required this.child});

  @override
  State<PalaceBackground> createState() => _PalaceBackgroundState();
}

class _PalaceBackgroundState extends State<PalaceBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) =>
              CustomPaint(painter: _PalacePainter(_c.value), size: Size.infinite),
        ),
      ),
      widget.child,
    ]);
  }
}

void _dome(Canvas c, double cx, double baseY, double w, double hh, Paint p) {
  final path = Path()
    ..moveTo(cx - w / 2, baseY)
    ..cubicTo(cx - w * 0.62, baseY - hh * 0.45, cx - w * 0.18,
        baseY - hh * 0.72, cx, baseY - hh)
    ..cubicTo(cx + w * 0.18, baseY - hh * 0.72, cx + w * 0.62,
        baseY - hh * 0.45, cx + w / 2, baseY)
    ..close();
  c.drawPath(path, p);
  c.drawRect(Rect.fromLTWH(cx - 1, baseY - hh * 1.2, 2, hh * 0.22), p);
  c.drawCircle(Offset(cx, baseY - hh * 1.2), 2.5, p);
}

void _minaret(Canvas c, double cx, double baseY, double w, double hh, Paint p) {
  c.drawRect(Rect.fromLTWH(cx - w / 2, baseY - hh, w, hh), p);
  c.drawRect(
      Rect.fromLTWH(cx - w * 0.85, baseY - hh * 0.8, w * 1.7, hh * 0.04), p);
  _dome(c, cx, baseY - hh, w * 1.5, w * 2.4, p);
}

void _arch(Canvas c, double x, double y, double w, double h, Paint p) {
  final path = Path()
    ..moveTo(x, y + h)
    ..lineTo(x, y + w / 2)
    ..arcToPoint(Offset(x + w, y + w / 2), radius: Radius.circular(w / 2))
    ..lineTo(x + w, y + h)
    ..close();
  c.drawPath(path, p);
}

void _cypress(Canvas c, double x, double baseY, double w, double hh, Paint p) {
  final path = Path()
    ..moveTo(x, baseY - hh)
    ..quadraticBezierTo(x + w, baseY - hh * 0.4, x + w * 0.3, baseY)
    ..lineTo(x - w * 0.3, baseY)
    ..quadraticBezierTo(x - w, baseY - hh * 0.4, x, baseY - hh)
    ..close();
  c.drawPath(path, p);
}

class _PalacePainter extends CustomPainter {
  final double t;
  _PalacePainter(this.t);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final rect = Rect.fromLTWH(0, 0, w, h);

    // آسمان
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1B0C38),
            Color(0xFF3B1A78),
            Color(0xFF8A3FA8),
            Color(0xFFE48AA8),
            Color(0xFFFFC98B),
          ],
          stops: [0.0, 0.3, 0.55, 0.78, 1.0],
        ).createShader(rect),
    );

    // ماه و هاله
    final mc = Offset(w * 0.8, h * 0.16);
    canvas.drawCircle(
      mc,
      w * 0.22,
      Paint()
        ..shader = const RadialGradient(
                colors: [Color(0x66FFE9B0), Color(0x00FFE9B0)])
            .createShader(Rect.fromCircle(center: mc, radius: w * 0.22)),
    );
    canvas.drawCircle(mc, w * 0.055, Paint()..color = const Color(0xFFFFF1CC));

    // ستاره‌های چشمک‌زن
    final rnd = math.Random(7);
    for (int i = 0; i < 46; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h * 0.6;
      final k = 1 + rnd.nextInt(3);
      final ph = rnd.nextDouble();
      final a = 0.25 + 0.75 * (0.5 + 0.5 * math.sin(2 * math.pi * (t * k + ph)));
      final r = 0.8 + rnd.nextDouble() * 1.6;
      canvas.drawCircle(
          Offset(x, y), r, Paint()..color = Color.fromRGBO(255, 240, 200, a));
    }

    // شکوفه‌های بنفش گوشه‌ها
    final pr = math.Random(3);
    for (int i = 0; i < 18; i++) {
      final left = i.isEven;
      final cx = left
          ? w * 0.02 + pr.nextDouble() * w * 0.2
          : w * 0.78 + pr.nextDouble() * w * 0.2;
      final cy = h * 0.03 + pr.nextDouble() * h * 0.16;
      final r = w * (0.03 + pr.nextDouble() * 0.04);
      final col = i % 3 == 0 ? const Color(0xFFE39BFF) : const Color(0xFFB66DFF);
      canvas.drawCircle(Offset(cx, cy), r, Paint()..color = col.withAlpha(120));
    }

    final y0 = h * 0.60;

    // لایه‌ی دور (حرکت کند)
    canvas.save();
    canvas.translate(math.sin(2 * math.pi * t) * 3, 0);
    final far = Paint()..color = const Color(0xFF6A3A9E).withAlpha(150);
    for (final fr in [0.06, 0.22, 0.78, 0.94]) {
      _dome(canvas, w * fr, y0, w * 0.14, h * 0.07, far);
    }
    _minaret(canvas, w * 0.15, y0, w * 0.018, h * 0.16, far);
    _minaret(canvas, w * 0.86, y0, w * 0.018, h * 0.16, far);
    canvas.drawRect(Rect.fromLTWH(-10, y0 - h * 0.02, w + 20, h * 0.03), far);
    canvas.restore();

    // قصر (لایه‌ی میانی)
    canvas.save();
    canvas.translate(math.sin(2 * math.pi * t) * 6, 0);
    final mid = Paint()..color = const Color(0xFF3A1A6E);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.2, y0 - h * 0.10, w * 0.6, h * 0.10), mid);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.38, y0 - h * 0.16, w * 0.24, h * 0.16), mid);
    _dome(canvas, w * 0.5, y0 - h * 0.16, w * 0.22, h * 0.13, mid);
    _dome(canvas, w * 0.27, y0 - h * 0.10, w * 0.12, h * 0.07, mid);
    _dome(canvas, w * 0.73, y0 - h * 0.10, w * 0.12, h * 0.07, mid);
    _minaret(canvas, w * 0.19, y0, w * 0.02, h * 0.22, mid);
    _minaret(canvas, w * 0.81, y0, w * 0.02, h * 0.22, mid);
    final glow = Paint()..color = const Color(0xFFFFD27A).withAlpha(235);
    for (final fr in [0.235, 0.30, 0.665, 0.73]) {
      _arch(canvas, w * fr, y0 - h * 0.075, w * 0.025, h * 0.04, glow);
    }
    _arch(canvas, w * 0.45, y0 - h * 0.12, w * 0.10, h * 0.12, glow);
    canvas.restore();

    // زمین
    final ground = Rect.fromLTRB(0, y0, w, h);
    canvas.drawRect(
      ground,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A1A6E), Color(0xFF1B0C38)],
        ).createShader(ground),
    );

    // حوض و آب‌نما
    final pool = Rect.fromCenter(
        center: Offset(w * 0.5, y0 + h * 0.07), width: w * 0.8, height: h * 0.05);
    canvas.drawOval(
      pool,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xAA2EC4B6), Color(0x552EC4B6)],
        ).createShader(pool),
    );
    for (int i = 0; i < 8; i++) {
      final px = w * (0.18 + 0.64 * ((i * 0.37) % 1.0));
      final py = y0 + h * 0.07 + ((i % 3) - 1) * h * 0.008;
      final a = 0.2 + 0.5 * (0.5 + 0.5 * math.sin(2 * math.pi * (t * 2 + i / 8)));
      canvas.drawOval(
          Rect.fromCenter(center: Offset(px, py), width: w * 0.05, height: 2),
          Paint()..color = Color.fromRGBO(255, 255, 255, a));
    }

    // سرو
    final tree = Paint()..color = const Color(0xFF1E2A5A);
    _cypress(canvas, w * 0.08, y0 + h * 0.06, w * 0.06, h * 0.22, tree);
    _cypress(canvas, w * 0.93, y0 + h * 0.06, w * 0.06, h * 0.22, tree);
    _cypress(canvas, w * 0.18, y0 + h * 0.07, w * 0.04, h * 0.14, tree);
    _cypress(canvas, w * 0.83, y0 + h * 0.07, w * 0.04, h * 0.14, tree);

    // سایه‌ی پایین برای خوانایی رابط
    final shade = Rect.fromLTRB(0, h * 0.5, w, h);
    canvas.drawRect(
      shade,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00120626), Color(0xDD120626)],
        ).createShader(shade),
    );
  }

  @override
  bool shouldRepaint(covariant _PalacePainter old) => old.t != t;
}

// ====================== ویجت‌های مشترک ======================

class CoinIcon extends StatelessWidget {
  final double size;
  const CoinIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [C.goldLight, C.gold, C.goldDark],
        ),
        border: Border.all(color: C.goldDark, width: size * 0.07),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 3, offset: Offset(0, 1.5))
        ],
      ),
      child: Icon(Icons.star_rounded, size: size * 0.62, color: C.goldDark),
    );
  }
}

class CoinBadge extends StatelessWidget {
  final VoidCallback? onPlus;
  const CoinBadge({super.key, this.onPlus});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (_, __) => Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [C.royal, C.purple]),
          border: Border.all(color: C.gold, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const CoinIcon(size: 26),
          const SizedBox(width: 6),
          Text(toFa(appState.coins),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
          if (onPlus != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onPlus,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, gradient: goldGradient),
                child: const Icon(Icons.add, size: 18, color: C.ink),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class OrnateFrame extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  const OrnateFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 20,
  });

  Widget _corner() => Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            gradient: goldGradient,
            border: Border.all(color: C.goldDark, width: 1),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, fit: StackFit.passthrough, children: [
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: goldGradient,
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 14, offset: Offset(0, 6))
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius - 3),
            color: C.goldDark,
          ),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius - 4.5),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3A1B78), Color(0xFF24104F)],
              ),
            ),
            child: child,
          ),
        ),
      ),
      PositionedDirectional(top: -3, start: -3, child: _corner()),
      PositionedDirectional(top: -3, end: -3, child: _corner()),
      PositionedDirectional(bottom: -3, start: -3, child: _corner()),
      PositionedDirectional(bottom: -3, end: -3, child: _corner()),
    ]);
  }
}

class GoldButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool purple;
  final double? width;
  const GoldButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.purple = false,
    this.width,
  });

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final colors = widget.purple
        ? const [C.amethyst, C.royal, C.purple]
        : const [C.goldLight, C.gold, C.goldDark];
    final fg = widget.purple ? Colors.white : C.ink;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: Opacity(
          opacity: enabled ? 1.0 : 0.5,
          child: Container(
            width: widget.width,
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
              ),
              border: Border.all(
                  color: widget.purple ? C.gold : C.goldDark, width: 2),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black54, blurRadius: 8, offset: Offset(0, 4))
              ],
            ),
            child: Row(
              mainAxisSize:
                  widget.width == null ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: fg, size: 22),
                  const SizedBox(width: 8),
                ],
                Text(widget.label,
                    style: TextStyle(
                        color: fg, fontWeight: FontWeight.w800, fontSize: 17)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RoundGoldButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  const RoundGoldButton(
      {super.key, required this.icon, required this.onTap, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: goldGradient,
          border: Border.all(color: C.goldDark, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 3))
          ],
        ),
        child: Icon(icon, color: C.ink, size: size * 0.55),
      ),
    );
  }
}

// ====================== دیالوگ برد با صندوقچه ======================

class WinDialog extends StatefulWidget {
  final int stars;
  final int reward;
  final bool hasNext;
  final VoidCallback onHome;
  final VoidCallback onNext;
  const WinDialog({
    super.key,
    required this.stars,
    required this.reward,
    required this.hasNext,
    required this.onHome,
    required this.onNext,
  });

  @override
  State<WinDialog> createState() => _WinDialogState();
}

class _WinDialogState extends State<WinDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400))
    ..forward();

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: OrnateFrame(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final t = _c.value;
            return Column(mainAxisSize: MainAxisSize.min, children: [
              ShaderMask(
                shaderCallback: (r) => goldGradient.createShader(r),
                child: const Text('آفرین!',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 150,
                width: 220,
                child: CustomPaint(painter: _ChestPainter(t)),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (int i = 0; i < 3; i++)
                  Transform.scale(
                    scale: Curves.elasticOut
                        .transform(((t - 0.45 - i * 0.1) / 0.3).clamp(0.0, 1.0).toDouble()),
                    child: Icon(Icons.star_rounded,
                        size: 46,
                        color: i < widget.stars ? C.gold : Colors.white24),
                  ),
              ]),
              const SizedBox(height: 10),
              if (widget.reward > 0)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const CoinIcon(size: 28),
                  const SizedBox(width: 8),
                  Text('+${toFa(widget.reward)} سکه',
                      style: const TextStyle(
                          color: C.goldLight,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                ])
              else
                const Text('مرحله حل شد',
                    style: TextStyle(color: C.sand, fontSize: 18)),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                GoldButton(
                  label: 'خانه',
                  purple: true,
                  onTap: () {
                    Navigator.pop(context);
                    widget.onHome();
                  },
                ),
                if (widget.hasNext) ...[
                  const SizedBox(width: 12),
                  GoldButton(
                    label: 'مرحله‌ی بعد',
                    onTap: () {
                      Navigator.pop(context);
                      widget.onNext();
                    },
                  ),
                ],
              ]),
            ]);
          },
        ),
      ),
    );
  }
}

class _ChestPainter extends CustomPainter {
  final double t;
  _ChestPainter(this.t);

  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    final base = s.height - 12;
    const bw = 104.0, bh = 52.0;
    final open = Curves.easeOutBack.transform((t / 0.35).clamp(0.0, 1.0).toDouble());
    final mouth = Offset(cx, base - bh);

    // پرتوهای نور
    if (open > 0.05) {
      for (int i = 0; i < 9; i++) {
        final ang = -math.pi * (0.08 + 0.84 * i / 8);
        final p = Path()
          ..moveTo(mouth.dx, mouth.dy)
          ..lineTo(mouth.dx + math.cos(ang - 0.07) * 120,
              mouth.dy + math.sin(ang - 0.07) * 120)
          ..lineTo(mouth.dx + math.cos(ang + 0.07) * 120,
              mouth.dy + math.sin(ang + 0.07) * 120)
          ..close();
        canvas.drawPath(
            p,
            Paint()
              ..color = const Color(0xFFFFE39A)
                  .withAlpha((70 * open.clamp(0.0, 1.0)).round()));
      }
    }

    // بدنه
    final bodyRect = Rect.fromLTWH(cx - bw / 2, base - bh, bw, bh);
    final body = RRect.fromRectAndRadius(bodyRect, const Radius.circular(8));
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF9A5B2C), Color(0xFF5E2F14)],
        ).createShader(bodyRect),
    );
    final gold = Paint()..shader = goldGradient.createShader(bodyRect);
    canvas.drawRect(Rect.fromLTWH(cx - 8, base - bh, 16, bh), gold);
    canvas.drawRect(Rect.fromLTWH(cx - bw / 2, base - bh, bw, 5), gold);
    canvas.drawRect(Rect.fromLTWH(cx - bw / 2, base - 6, bw, 6), gold);

    // درخشش داخل صندوقچه
    if (open > 0.1) {
      canvas.drawOval(
          Rect.fromCenter(center: mouth, width: bw * 0.8, height: 14),
          Paint()
            ..color = const Color(0xFFFFE39A)
                .withAlpha((230 * open.clamp(0.0, 1.0)).round()));
    }

    // درپوش
    canvas.save();
    canvas.translate(cx - bw / 2, base - bh);
    canvas.rotate(-open * 1.15);
    final lidRect = Rect.fromLTWH(0, -28, bw, 28);
    canvas.drawRRect(
      RRect.fromRectAndCorners(lidRect,
          topLeft: const Radius.circular(16), topRight: const Radius.circular(16)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB36B35), Color(0xFF7A3D1A)],
        ).createShader(lidRect),
    );
    canvas.drawRect(
        Rect.fromLTWH(bw / 2 - 8, -28, 16, 28),
        Paint()..shader = goldGradient.createShader(lidRect));
    canvas.restore();

    // قفل (فقط وقتی بسته است)
    if (open < 0.2) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(cx - 8, base - bh - 8, 16, 18), const Radius.circular(4)),
          Paint()..color = C.goldDark);
    }

    // سکه‌های پرتابی
    final p = ((t - 0.3) / 0.5).clamp(0.0, 1.0).toDouble();
    if (p > 0 && p < 1) {
      final ease = Curves.easeOut.transform(p);
      final alpha = p < 0.8 ? 255 : (255 * (1 - p) / 0.2).round();
      for (int i = 0; i < 12; i++) {
        final ang = -math.pi * (0.12 + 0.76 * i / 11);
        final dist = 70 + (i % 3) * 18;
        final x = mouth.dx + math.cos(ang) * dist * ease;
        final y = mouth.dy + math.sin(ang) * dist * ease + 40 * p * p;
        canvas.drawCircle(Offset(x, y), 8,
            Paint()..color = C.goldDark.withAlpha(alpha));
        canvas.drawCircle(Offset(x, y), 6.2,
            Paint()..color = C.gold.withAlpha(alpha));
        canvas.drawCircle(Offset(x - 1.5, y - 1.5), 2,
            Paint()..color = C.goldLight.withAlpha(alpha));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChestPainter old) => old.t != t;
}
