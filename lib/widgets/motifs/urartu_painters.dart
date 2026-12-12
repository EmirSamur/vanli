import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/category.dart';

/// Urartu motiflerinin kodla çizimi.
///
/// Van, Urartu krallığının başkenti Tuşpa'ydı. Kalkan, kemer ve kale
/// duvarlarındaki dört motif uygulamanın görsel dilini oluşturur:
/// rozet, hayat ağacı, zikzak/baklava bordür ve kale burcu.
abstract final class UrartuMotifs {
  static Paint _fill(Color c) => Paint()
    ..color = c
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  static Paint _stroke(Color c, double width, {StrokeCap cap = StrokeCap.round}) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap
    ..isAntiAlias = true;

  // ---------------------------------------------------------------------------
  // ROZET: dış halka, testere dişi bant, badem yapraklar, merkez
  // ---------------------------------------------------------------------------
  static void rosette(Canvas canvas, Offset c, double r, Color ink, {int petals = 12, double rotation = 0}) {
    final fill = _fill(ink);

    canvas.drawCircle(c, r, _stroke(ink, r * 0.045));

    // Testere dişi bant
    final teeth = Path();
    final n = petals * 3;
    for (var i = 0; i < n; i++) {
      final a0 = rotation + i * 2 * math.pi / n;
      final a1 = rotation + (i + 0.5) * 2 * math.pi / n;
      final a2 = rotation + (i + 1) * 2 * math.pi / n;
      teeth
        ..moveTo(c.dx + math.cos(a0) * r * 0.95, c.dy + math.sin(a0) * r * 0.95)
        ..lineTo(c.dx + math.cos(a1) * r * 0.84, c.dy + math.sin(a1) * r * 0.84)
        ..lineTo(c.dx + math.cos(a2) * r * 0.95, c.dy + math.sin(a2) * r * 0.95)
        ..close();
    }
    canvas.drawPath(teeth, fill);

    canvas.drawCircle(c, r * 0.78, _stroke(ink, r * 0.03));

    // Badem biçimli yapraklar
    final leaves = Path();
    for (var i = 0; i < petals; i++) {
      final a = rotation + i * 2 * math.pi / petals;
      final ca = math.cos(a), sa = math.sin(a);
      final px = -sa, py = ca;
      final r0 = r * 0.16, r1 = r * 0.70, w = r * 0.17;
      final m1 = r0 + (r1 - r0) * 0.35, m2 = r0 + (r1 - r0) * 0.8;
      final ax = c.dx + ca * r0, ay = c.dy + sa * r0;
      final bx = c.dx + ca * r1, by = c.dy + sa * r1;
      leaves
        ..moveTo(ax, ay)
        ..cubicTo(c.dx + ca * m1 + px * w, c.dy + sa * m1 + py * w, c.dx + ca * m2 + px * w * 0.7,
            c.dy + sa * m2 + py * w * 0.7, bx, by)
        ..cubicTo(c.dx + ca * m2 - px * w * 0.7, c.dy + sa * m2 - py * w * 0.7, c.dx + ca * m1 - px * w,
            c.dy + sa * m1 - py * w, ax, ay)
        ..close();
    }
    canvas.drawPath(leaves, fill);

    // Yaprak aralarında noktalar
    for (var i = 0; i < petals; i++) {
      final a = rotation + (i + 0.5) * 2 * math.pi / petals;
      canvas.drawCircle(Offset(c.dx + math.cos(a) * r * 0.66, c.dy + math.sin(a) * r * 0.66), r * 0.035, fill);
    }
    canvas.drawCircle(c, r * 0.13, fill);
  }

  // ---------------------------------------------------------------------------
  // HAYAT AĞACI: gövde, kıvrımlı (volüt) dallar, palmet taç
  // ---------------------------------------------------------------------------
  static void tree(Canvas canvas, Rect box, Color ink) {
    final x = box.left, y = box.top, w = box.width, h = box.height;
    final cx = x + w / 2;
    final fill = _fill(ink);
    final line = _stroke(ink, w * 0.035);

    // Gövde
    canvas.drawPath(
      Path()
        ..moveTo(cx - w * 0.035, y + h * 0.95)
        ..lineTo(cx - w * 0.025, y + h * 0.18)
        ..lineTo(cx + w * 0.025, y + h * 0.18)
        ..lineTo(cx + w * 0.035, y + h * 0.95)
        ..close(),
      fill,
    );
    // Kaide
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.22, y + h * 0.93, w * 0.44, h * 0.04), fill);
    canvas.drawRect(Rect.fromLTWH(cx - w * 0.14, y + h * 0.89, w * 0.28, h * 0.04), fill);

    // Üç kat dal
    const levels = [0.78, 0.60, 0.42];
    for (var k = 0; k < levels.length; k++) {
      final by = y + h * levels[k];
      final span = w * (0.40 - k * 0.07);
      for (final d in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(cx, by)
            ..cubicTo(cx + d * span * 0.35, by + h * 0.02, cx + d * span * 0.8, by - h * 0.02, cx + d * span,
                by - h * 0.10),
          line,
        );
        canvas.drawPath(_volute(cx + d * span, by - h * 0.10, w * 0.10, -d), line);
        canvas.drawCircle(Offset(cx + d * span * 0.55, by - h * 0.005), w * 0.025, fill);
      }
    }

    // Palmet taç
    final top = y + h * 0.18;
    final crown = Path();
    for (var i = 0; i < 7; i++) {
      final a = -math.pi / 2 + (i - 3) * 0.32;
      final len = h * (i.isEven ? 0.15 : 0.12);
      final ex = cx + math.cos(a) * len, ey = top + math.sin(a) * len;
      crown
        ..moveTo(cx, top)
        ..cubicTo(cx + math.cos(a - 0.18) * len * 0.6, top + math.sin(a - 0.18) * len * 0.6, ex, ey, ex, ey)
        ..cubicTo(ex, ey, cx + math.cos(a + 0.18) * len * 0.6, top + math.sin(a + 0.18) * len * 0.6, cx, top)
        ..close();
    }
    canvas.drawPath(crown, fill);
    canvas.drawCircle(Offset(cx, top), w * 0.04, fill);
  }

  /// Dal ucundaki küçük sarmal kıvrım
  static Path _volute(double x, double y, double s, double dir) => Path()
    ..moveTo(x, y)
    ..cubicTo(x + dir * s * 0.9, y - s * 0.1, x + dir * s * 0.9, y - s * 0.9, x + dir * s * 0.35, y - s * 0.8)
    ..cubicTo(x + dir * s * 0.05, y - s * 0.72, x + dir * s * 0.15, y - s * 0.35, x + dir * s * 0.45, y - s * 0.45);

  // ---------------------------------------------------------------------------
  // ZİKZAK / BAKLAVA BORDÜR (Urartu kemer bordürü ve kilim kenarı)
  // ---------------------------------------------------------------------------
  static void zigzagBand(Canvas canvas, Rect box, Color ink, Color accent) {
    final x = box.left, y = box.top, w = box.width, h = box.height;
    final fill = _fill(ink);
    final inner = _fill(accent);

    canvas.drawRect(Rect.fromLTWH(x, y, w, h * 0.06), fill);
    canvas.drawRect(Rect.fromLTWH(x, y + h * 0.94, w, h * 0.06), fill);

    final n = math.max(4, (w / (h * 0.5)).floor());
    final step = w / n;
    final diamonds = Path();
    final centers = Path();
    for (var i = 0; i < n; i++) {
      final mx = x + step * (i + 0.5), my = y + h / 2;
      diamonds
        ..moveTo(mx, y + h * 0.16)
        ..lineTo(x + step * (i + 1) - step * 0.08, my)
        ..lineTo(mx, y + h * 0.84)
        ..lineTo(x + step * i + step * 0.08, my)
        ..close();
      centers
        ..moveTo(mx, my - h * 0.14)
        ..lineTo(mx + step * 0.14, my)
        ..lineTo(mx, my + h * 0.14)
        ..lineTo(mx - step * 0.14, my)
        ..close();
    }
    final teeth = Path();
    for (var i = 0; i <= n; i++) {
      final gx = x + step * i;
      teeth
        ..moveTo(gx - step * 0.18, y + h * 0.06)
        ..lineTo(gx, y + h * 0.3)
        ..lineTo(gx + step * 0.18, y + h * 0.06)
        ..close()
        ..moveTo(gx - step * 0.18, y + h * 0.94)
        ..lineTo(gx, y + h * 0.7)
        ..lineTo(gx + step * 0.18, y + h * 0.94)
        ..close();
    }
    canvas.save();
    canvas.clipRect(box);
    canvas.drawPath(diamonds, fill);
    canvas.drawPath(centers, inner);
    canvas.drawPath(teeth, fill);
    canvas.restore();
  }

  /// Kilim kapağı: iki bordür arasında çengelli büyük baklava
  static void kilim(Canvas canvas, Rect box, Color ink, Color accent) {
    final x = box.left, y = box.top, w = box.width, h = box.height;
    final bh = h * 0.16;
    zigzagBand(canvas, Rect.fromLTWH(x, y + h * 0.04, w, bh), ink, accent);
    zigzagBand(canvas, Rect.fromLTWH(x, y + h * 0.80, w, bh), ink, accent);

    final c = box.center;
    final r = h * 0.26;
    Path diamond(double s) => Path()
      ..moveTo(c.dx, c.dy - s)
      ..lineTo(c.dx + s * 1.3, c.dy)
      ..lineTo(c.dx, c.dy + s)
      ..lineTo(c.dx - s * 1.3, c.dy)
      ..close();
    canvas.drawPath(diamond(r), _fill(ink));
    canvas.drawPath(diamond(r * 0.62), _fill(accent));
    canvas.drawPath(diamond(r * 0.3), _fill(ink));

    // Çengel (kanca) motifleri
    final hook = _stroke(ink, r * 0.12, cap: StrokeCap.square);
    for (final d in const [-1.0, 1.0]) {
      final ex = c.dx + d * r * 1.3;
      final hx = ex + d * r * 0.4;
      canvas
        ..drawLine(Offset(ex, c.dy), Offset(hx, c.dy), hook)
        ..drawLine(Offset(hx, c.dy - r * 0.32), Offset(hx, c.dy + r * 0.32), hook)
        ..drawLine(Offset(hx, c.dy - r * 0.32), Offset(ex + d * r * 0.2, c.dy - r * 0.32), hook)
        ..drawLine(Offset(hx, c.dy + r * 0.32), Offset(ex + d * r * 0.2, c.dy + r * 0.32), hook);
    }
  }

  // ---------------------------------------------------------------------------
  // KALE: Van Kalesi kayalığı, basamaklı burç dişleri, kapı ve güneş kursu
  // ---------------------------------------------------------------------------
  static void fortress(Canvas canvas, Rect box, Color ink, Color accent) {
    final x = box.left, y = box.top, w = box.width, h = box.height;
    final fill = _fill(ink);
    final base = y + h * 0.95;

    // Kayalık
    canvas.drawPath(
      Path()
        ..moveTo(x, base)
        ..cubicTo(x + w * 0.1, y + h * 0.72, x + w * 0.25, y + h * 0.70, x + w * 0.38, y + h * 0.68)
        ..lineTo(x + w * 0.70, y + h * 0.66)
        ..cubicTo(x + w * 0.82, y + h * 0.67, x + w * 0.93, y + h * 0.76, x + w, base)
        ..close(),
      fill,
    );

    // Sur ve kuleler
    final wx0 = x + w * 0.2, wx1 = x + w * 0.8;
    final wallTop = y + h * 0.40;
    canvas.drawRect(Rect.fromLTRB(wx0, wallTop, wx1, y + h * 0.69), fill);
    final towers = [wx0 - w * 0.02, wx1 - w * 0.10];
    for (final tx in towers) {
      canvas.drawRect(Rect.fromLTWH(tx, wallTop - h * 0.10, w * 0.12, h * 0.40), fill);
    }

    // Urartu tipi basamaklı burç dişleri
    void merlons(double x0, double x1, double top, double size) {
      final count = math.max(2, ((x1 - x0) / (size * 1.6)).floor());
      final gap = (x1 - x0) / count;
      for (var i = 0; i < count; i++) {
        final mx = x0 + gap * i + (gap - size) / 2;
        canvas
          ..drawRect(Rect.fromLTWH(mx, top - size * 0.35, size, size * 0.35 + 0.5), fill)
          ..drawRect(Rect.fromLTWH(mx + size * 0.2, top - size * 0.7, size * 0.6, size * 0.35 + 0.5), fill)
          ..drawRect(Rect.fromLTWH(mx + size * 0.38, top - size * 0.95, size * 0.24, size * 0.25 + 0.5), fill);
      }
    }

    merlons(wx0 + w * 0.10, wx1 - w * 0.10, wallTop, w * 0.07);
    for (final tx in towers) {
      merlons(tx, tx + w * 0.12, wallTop - h * 0.10, w * 0.055);
    }

    // Taş sıraları ve kapı
    final joints = _stroke(accent, h * 0.006, cap: StrokeCap.butt);
    for (var r = 1; r < 5; r++) {
      final yy = wallTop + r * (y + h * 0.69 - wallTop) / 5;
      canvas.drawLine(Offset(wx0 + w * 0.10, yy), Offset(wx1 - w * 0.10, yy), joints);
    }
    final gw = w * 0.12;
    final gx = x + w * 0.5 - gw / 2;
    canvas.drawPath(
      Path()
        ..moveTo(gx, y + h * 0.69)
        ..lineTo(gx, y + h * 0.56)
        ..arcTo(Rect.fromCircle(center: Offset(gx + gw / 2, y + h * 0.56), radius: gw / 2), math.pi, math.pi, false)
        ..lineTo(gx + gw, y + h * 0.69)
        ..close(),
      _fill(accent),
    );

    // Güneş kursu
    canvas.drawCircle(Offset(x + w * 0.5, y + h * 0.16), w * 0.06, _fill(accent));
  }

  /// Kategori motifini kutuya yerleştirir. [seed] aynı kategorideki
  /// ürünlerin kapaklarının birbirinden biraz farklı olmasını sağlar.
  static void paint(Canvas canvas, Size size, Motif motif, Color ink, Color accent, {int seed = 0}) {
    final w = size.width, h = size.height;
    final s = math.min(w, h);
    switch (motif) {
      case Motif.rosette:
        rosette(canvas, Offset(w / 2, h / 2), s * 0.36, ink,
            petals: const [8, 10, 12, 16][seed % 4], rotation: seed * 0.2);
      case Motif.tree:
        tree(canvas, Rect.fromLTWH(w / 2 - s * 0.4, h * 0.08, s * 0.8, h * 0.84), ink);
      case Motif.zigzag:
        kilim(canvas, Offset.zero & size, ink, accent);
      case Motif.fortress:
        fortress(canvas, Rect.fromLTWH(0, h * 0.04, w, h * 0.92), ink, accent);
    }
  }
}

/// Bir kategorinin motifini çizen painter (ürün kapakları ve kategori kartları)
class MotifPainter extends CustomPainter {
  const MotifPainter({required this.motif, required this.ink, required this.accent, this.seed = 0});

  final Motif motif;
  final Color ink;
  final Color accent;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) => UrartuMotifs.paint(canvas, size, motif, ink, accent, seed: seed);

  @override
  bool shouldRepaint(MotifPainter old) =>
      old.motif != motif || old.ink != ink || old.accent != accent || old.seed != seed;
}

/// Bölüm ayırıcı olarak kullanılan ince zikzak bordür
class ZigzagBandPainter extends CustomPainter {
  const ZigzagBandPainter({required this.ink, required this.accent});

  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) => UrartuMotifs.zigzagBand(canvas, Offset.zero & size, ink, accent);

  @override
  bool shouldRepaint(ZigzagBandPainter old) => old.ink != ink || old.accent != accent;
}

/// Uygulama logosu olarak küçük rozet
class RosetteLogo extends StatelessWidget {
  const RosetteLogo({super.key, this.size = 28, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: MotifPainter(motif: Motif.rosette, ink: ink, accent: ink, seed: 2)),
    );
  }
}
