import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/district.dart';
import '../theme/palette.dart';

/// Van Gölü ve ilçeleri gösteren, kodla çizilmiş etkileşimli harita.
///
/// Göl kıyısı, Catmull-Rom eğrisiyle yumuşatılmış bir çokgendir. İlçe
/// noktalarının büyüklüğü o ilçedeki ürün sayısına göre değişir. Bir ilçeye
/// dokunulduğunda [onDistrictTap] çağrılır.
class VanMap extends StatelessWidget {
  const VanMap({
    super.key,
    required this.districts,
    required this.productCounts,
    this.selectedId,
    this.onDistrictTap,
    this.compact = false,
  });

  final List<District> districts;
  final Map<String, int> productCounts;
  final String? selectedId;
  final ValueChanged<District>? onDistrictTap;

  /// Küçük gösterimde sadece seçili ilçenin adı yazılır
  final bool compact;

  /// Van Gölü kıyı çizgisi (0–1 arası koordinatlar, stilize)
  static const lakeOutline = <Offset>[
    Offset(0.08, 0.72), Offset(0.13, 0.60), Offset(0.22, 0.50), Offset(0.32, 0.40),
    Offset(0.42, 0.30), Offset(0.50, 0.20), Offset(0.58, 0.15), Offset(0.66, 0.17),
    Offset(0.71, 0.24), Offset(0.70, 0.31), Offset(0.73, 0.38), Offset(0.72, 0.47),
    Offset(0.69, 0.55), Offset(0.63, 0.62), Offset(0.56, 0.67), Offset(0.47, 0.70),
    Offset(0.38, 0.73), Offset(0.28, 0.77), Offset(0.18, 0.80), Offset(0.11, 0.78),
  ];

  static const akdamar = Offset(0.50, 0.63);

  static double pinRadius(int count) => count == 0 ? 5 : 8 + count * 2.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxWidth / 1.35);
        final painter = _VanMapPainter(
          districts: districts,
          counts: productCounts,
          selectedId: selectedId,
          compact: compact,
          labelColor: scheme.onSurface,
          mutedColor: scheme.onSurface.withValues(alpha: 0.45),
          landColor: dark ? Palette.nightCard : Palette.paper,
        );
        return Semantics(
          label: 'Van haritası. İlçeye dokunarak o ilçenin ürünlerini görebilirsin.',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: onDistrictTap == null
                ? null
                : (details) {
                    final hit = painter.hitTest(details.localPosition, size);
                    if (hit != null) onDistrictTap!(hit);
                  },
            child: CustomPaint(size: size, painter: painter),
          ),
        );
      },
    );
  }
}

class _VanMapPainter extends CustomPainter {
  _VanMapPainter({
    required this.districts,
    required this.counts,
    required this.selectedId,
    required this.compact,
    required this.labelColor,
    required this.mutedColor,
    required this.landColor,
  });

  final List<District> districts;
  final Map<String, int> counts;
  final String? selectedId;
  final bool compact;
  final Color labelColor;
  final Color mutedColor;
  final Color landColor;

  static const _pad = 14.0;

  Offset _pos(Offset unit, Size size) =>
      Offset(_pad + unit.dx * (size.width - _pad * 2), _pad + unit.dy * (size.height - _pad * 2));

  Path _lakePath(Size size) {
    final p = VanMap.lakeOutline.map((o) => _pos(o, size)).toList();
    final n = p.length;
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n; i++) {
      final p0 = p[(i - 1 + n) % n], p1 = p[i], p2 = p[(i + 1) % n], p3 = p[(i + 2) % n];
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }
    return path..close();
  }

  /// Dokunulan noktaya en yakın ilçe (parmak için geniş tolerans)
  District? hitTest(Offset point, Size size) {
    District? best;
    var bestDist = double.infinity;
    for (final d in districts) {
      final dist = (_pos(Offset(d.x, d.y), size) - point).distance;
      final tolerance = VanMap.pinRadius(counts[d.id] ?? 0) + 22;
      if (dist < tolerance && dist < bestDist) {
        best = d;
        bestDist = dist;
      }
    }
    return best;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Kara zemini
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
      Paint()..color = landColor,
    );

    // Göl
    final lake = _lakePath(size);
    canvas.drawPath(lake, Paint()..color = Palette.lake);
    canvas.drawPath(
      lake,
      Paint()
        ..color = Palette.lakeDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Dalga çizgileri
    canvas.save();
    canvas.clipPath(lake);
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (var k = 0; k < 16; k++) {
      final y0 = size.height * (0.1 + k * 0.05);
      final path = Path()..moveTo(0, y0);
      for (var t = 0; t <= 60; t++) {
        path.lineTo(size.width * t / 60, y0 + math.sin(t * 0.7 + k) * 2.6);
      }
      canvas.drawPath(path, wave);
    }
    canvas.restore();

    // Akdamar Adası
    final island = _pos(VanMap.akdamar, size);
    canvas.drawCircle(island, 5, Paint()..color = Palette.bronze);
    if (!compact) {
      _text(canvas, 'Akdamar', island.translate(0, -16), size,
          const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600));
      _text(canvas, 'VAN GÖLÜ', _pos(const Offset(0.40, 0.48), size), size,
          TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 3));
    }

    // İlçeler
    for (final d in districts) {
      final count = counts[d.id] ?? 0;
      final selected = d.id == selectedId;
      final center = _pos(Offset(d.x, d.y), size);
      final r = VanMap.pinRadius(count) * (compact ? 0.8 : 1);
      final color = selected ? Palette.madder : (count > 0 ? Palette.bronze : mutedColor);

      if (selected) {
        canvas.drawCircle(center, r + 6, Paint()..color = Palette.madder.withValues(alpha: 0.25));
      }
      canvas.drawCircle(center, r, Paint()..color = color);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      if (count > 0 && !compact) {
        _text(canvas, '$count', center, size,
            const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800));
      }
      if (!compact || selected) {
        _text(
          canvas,
          d.name,
          center.translate(0, r + 11),
          size,
          TextStyle(
            color: count > 0 ? labelColor : mutedColor,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        );
      }
    }
  }

  /// Metni verilen noktanın ortasına, harita kenarından taşmayacak şekilde yazar
  void _text(Canvas canvas, String text, Offset center, Size size, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    var dx = center.dx - tp.width / 2;
    dx = dx.clamp(4.0, size.width - tp.width - 4).toDouble();
    var dy = center.dy - tp.height / 2;
    dy = dy.clamp(2.0, size.height - tp.height - 2).toDouble();
    tp
      ..paint(canvas, Offset(dx, dy))
      ..dispose();
  }

  @override
  bool shouldRepaint(_VanMapPainter old) =>
      old.selectedId != selectedId ||
      old.counts != counts ||
      old.labelColor != labelColor ||
      old.landColor != landColor ||
      old.compact != compact;
}
