import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/district.dart';
import '../theme/palette.dart';
import 'van_geo.dart';

/// Van ilini, ilçe sınırlarını ve Van Gölü'nü gerçek harita verisiyle çizen
/// etkileşimli harita (veri: [VanGeo]).
///
/// Bir ilçenin alanına dokunulduğunda [onDistrictTap] çağrılır. İlçe
/// noktalarının büyüklüğü o ilçedeki ürün sayısına göre değişir.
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

  static double pinRadius(int count) => count == 0 ? 4 : 6 + count * 1.6;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxWidth / VanGeo.aspect);
        final painter = _VanMapPainter(
          districts: districts,
          counts: productCounts,
          selectedId: selectedId,
          compact: compact,
          labelColor: scheme.onSurface,
          mutedColor: scheme.onSurface.withValues(alpha: 0.45),
          outsideColor: dark ? Palette.night : Palette.bone,
          regionColor: dark ? Palette.nightCard : Palette.paper,
          borderColor: dark ? const Color(0xFF4A4037) : const Color(0xFFD9CBB6),
        );
        return Semantics(
          label: 'Van haritası. İlçeye dokunarak o ilçenin ürünlerini görebilirsin.',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: onDistrictTap == null
                ? null
                : (details) {
                    final hit = painter.districtAt(details.localPosition, size);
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
    required this.outsideColor,
    required this.regionColor,
    required this.borderColor,
  });

  final List<District> districts;
  final Map<String, int> counts;
  final String? selectedId;
  final bool compact;
  final Color labelColor;
  final Color mutedColor;
  final Color outsideColor;
  final Color regionColor;
  final Color borderColor;

  static const _pad = 10.0;

  Offset _pos(Offset unit, Size size) =>
      Offset(_pad + unit.dx * (size.width - _pad * 2), _pad + unit.dy * (size.height - _pad * 2));

  Path _path(List<Offset> points, Size size) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = _pos(points[i], size);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  /// Dokunulan ilçe: önce ilçe alanına (göl hariç), olmazsa en yakın noktaya bakılır.
  District? districtAt(Offset point, Size size) {
    final inLake = _path(VanGeo.lake, size).contains(point);
    if (!inLake) {
      for (final d in districts) {
        final shape = VanGeo.districts[d.id];
        if (shape != null && _path(shape, size).contains(point)) return d;
      }
    }
    District? best;
    var bestDist = double.infinity;
    for (final d in districts) {
      final dist = (_pos(Offset(d.x, d.y), size) - point).distance;
      final tolerance = VanMap.pinRadius(counts[d.id] ?? 0) + 18;
      if (dist < tolerance && dist < bestDist) {
        best = d;
        bestDist = dist;
      }
    }
    return best;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20));
    canvas.save();
    canvas.clipRRect(frame);

    // İl dışı (komşu iller)
    canvas.drawRect(Offset.zero & size, Paint()..color = outsideColor);

    // İlçeler
    final border = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeJoin = StrokeJoin.round;
    for (final d in districts) {
      final shape = VanGeo.districts[d.id];
      if (shape == null) continue;
      final path = _path(shape, size);
      final selected = d.id == selectedId;
      canvas.drawPath(
        path,
        Paint()..color = selected ? Color.alphaBlend(Palette.madder.withValues(alpha: 0.18), regionColor) : regionColor,
      );
      canvas.drawPath(path, border);
    }

    // İl sınırı
    canvas.drawPath(
      _path(VanGeo.province, size),
      Paint()
        ..color = Palette.bronze
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );

    // Göl
    final lake = _path(VanGeo.lake, size);
    canvas.drawPath(lake, Paint()..color = Palette.lake);
    canvas.save();
    canvas.clipPath(lake);
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var k = 0; k < 14; k++) {
      final y0 = size.height * (0.12 + k * 0.035);
      final path = Path()..moveTo(0, y0);
      for (var t = 0; t <= 60; t++) {
        path.lineTo(size.width * t / 60, y0 + math.sin(t * 0.7 + k) * 2.2);
      }
      canvas.drawPath(path, wave);
    }
    canvas.restore();
    canvas.drawPath(
      lake,
      Paint()
        ..color = Palette.lakeDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );

    // Akdamar Adası
    final island = _pos(VanGeo.akdamar, size);
    canvas.drawCircle(island, compact ? 3 : 4, Paint()..color = Palette.bronzeLight);
    if (!compact) {
      _text(canvas, 'Akdamar', island.translate(0, -13), size,
          const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600));
      _text(canvas, 'VAN GÖLÜ', _pos(const Offset(0.24, 0.43), size), size,
          TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 3));
      _text(canvas, 'BİTLİS', _pos(const Offset(0.07, 0.62), size), size,
          TextStyle(color: mutedColor, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.5));
    }

    // İlçe noktaları ve adları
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
          ..strokeWidth = 1.6,
      );
      if (count > 0 && !compact) {
        _text(canvas, '$count', center, size,
            const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800));
      }
      if (!compact || selected) {
        _text(
          canvas,
          d.name,
          center.translate(0, r + 9),
          size,
          TextStyle(
            color: count > 0 || selected ? labelColor : mutedColor,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        );
      }
    }

    canvas.restore();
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
      old.regionColor != regionColor ||
      old.compact != compact;
}
