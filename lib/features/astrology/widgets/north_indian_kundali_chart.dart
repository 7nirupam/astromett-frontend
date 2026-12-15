import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../models/kundali_models.dart';

/// Stitch-matched North Indian Diamond Kundali Chart (D1 Rashi / D9 Navamsa).
/// Features rounded purple border, corner-to-corner & inner-diamond divisions
/// broken around the central sacred `ॐ` medallion with four-point stars,
/// `▲ Asc` marker at House 1, muted purple Rashi numbers, and interactive
/// house hit-testing.
class NorthIndianKundaliChart extends StatelessWidget {
  final DivisionalChartData chart;
  final bool showDegrees;
  final bool showRetrogradeAndCombust;
  final int? selectedHouseNumber;
  final ValueChanged<int>? onHouseTap;
  final double maxSize;

  const NorthIndianKundaliChart({
    super.key,
    required this.chart,
    this.showDegrees = true,
    this.showRetrogradeAndCombust = true,
    this.selectedHouseNumber,
    this.onHouseTap,
    this.maxSize = 440,
  });

  // 12 North Indian polygons in normalized [0..1] x [0..1] chart coordinates.
  static final List<List<Offset>> _housePolygons = [
    // H1: Top diamond
    [const Offset(0.5, 0), const Offset(0.75, 0.25), const Offset(0.5, 0.5), const Offset(0.25, 0.25)],
    // H2: Top-left upper triangle
    [const Offset(0, 0), const Offset(0.5, 0), const Offset(0.25, 0.25)],
    // H3: Top-left side triangle
    [const Offset(0, 0), const Offset(0.25, 0.25), const Offset(0, 0.5)],
    // H4: Left diamond
    [const Offset(0, 0.5), const Offset(0.25, 0.25), const Offset(0.5, 0.5), const Offset(0.25, 0.75)],
    // H5: Bottom-left side triangle
    [const Offset(0, 0.5), const Offset(0.25, 0.75), const Offset(0, 1)],
    // H6: Bottom-left bottom triangle
    [const Offset(0, 1), const Offset(0.25, 0.75), const Offset(0.5, 1)],
    // H7: Bottom diamond
    [const Offset(0.5, 0.5), const Offset(0.25, 0.75), const Offset(0.5, 1), const Offset(0.75, 0.75)],
    // H8: Bottom-right bottom triangle
    [const Offset(0.5, 1), const Offset(0.75, 0.75), const Offset(1, 1)],
    // H9: Bottom-right side triangle
    [const Offset(1, 0.5), const Offset(1, 1), const Offset(0.75, 0.75)],
    // H10: Right diamond
    [const Offset(0.5, 0.5), const Offset(0.75, 0.25), const Offset(1, 0.5), const Offset(0.75, 0.75)],
    // H11: Top-right side triangle
    [const Offset(1, 0), const Offset(1, 0.5), const Offset(0.75, 0.25)],
    // H12: Top-right upper triangle
    [const Offset(0.5, 0), const Offset(1, 0), const Offset(0.75, 0.25)],
  ];

  // Exact placement anchor for Rashi numbers (normalized).
  static const List<Offset> _rashiNumberAnchors = [
    Offset(0.50, 0.315), // H1 above Om circle
    Offset(0.25, 0.205), // H2
    Offset(0.195, 0.255), // H3
    Offset(0.320, 0.50), // H4 left of Om circle
    Offset(0.195, 0.745), // H5
    Offset(0.25, 0.795), // H6
    Offset(0.50, 0.685), // H7 below Om circle
    Offset(0.75, 0.795), // H8
    Offset(0.805, 0.745), // H9
    Offset(0.680, 0.50), // H10 right of Om circle
    Offset(0.805, 0.255), // H11
    Offset(0.75, 0.205), // H12
  ];

  // Visual center for planet list labels inside each polygon.
  static const List<Offset> _planetAnchors = [
    Offset(0.50, 0.210), // H1 below "Asc"
    Offset(0.25, 0.100), // H2
    Offset(0.10, 0.255), // H3
    Offset(0.18, 0.500), // H4
    Offset(0.10, 0.745), // H5
    Offset(0.25, 0.900), // H6
    Offset(0.50, 0.805), // H7
    Offset(0.75, 0.900), // H8
    Offset(0.90, 0.745), // H9
    Offset(0.82, 0.500), // H10
    Offset(0.90, 0.255), // H11
    Offset(0.75, 0.100), // H12
  ];

  static const List<double> _planetMaxWidths = [
    0.34, // H1
    0.29, // H2
    0.16, // H3
    0.22, // H4
    0.16, // H5
    0.29, // H6
    0.34, // H7
    0.29, // H8
    0.16, // H9
    0.22, // H10
    0.16, // H11
    0.29, // H12
  ];

  int? _hitTestHouse(Offset localPos, double size) {
    final norm = Offset(localPos.dx / size, localPos.dy / size);
    for (var i = 0; i < _housePolygons.length; i++) {
      if (_pointInPolygon(norm, _housePolygons[i])) {
        return i + 1;
      }
    }
    return null;
  }

  static bool _pointInPolygon(Offset p, List<Offset> poly) {
    var inside = false;
    for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      final xi = poly[i].dx;
      final yi = poly[i].dy;
      final xj = poly[j].dx;
      final yj = poly[j].dy;
      final intersect = ((yi > p.dy) != (yj > p.dy)) &&
          (p.dx < (xj - xi) * (p.dy - yi) / ((yj - yi) == 0 ? 1e-9 : (yj - yi)) + xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final isDark = t.isDark;

    final borderStroke = isDark ? const Color(0xFFB794F4) : const Color(0xFF33095D);
    final ringStroke = isDark ? const Color(0xFF493A68) : const Color(0xFFCBBEDB);
    final canvasBg = isDark ? const Color(0xFF1E182B) : const Color(0xFFFEFBF6);
    final rashiColor = isDark ? const Color(0xFF9E84D0) : const Color(0xFFA789CE);
    final planetColor = isDark ? const Color(0xFFF3ECF8) : const Color(0xFF280B48);
    final highlightColor = t.primary.withValues(alpha: isDark ? 0.22 : 0.10);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxSize, maxHeight: maxSize),
        child: AspectRatio(
          aspectRatio: 1.0,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final s = constraints.biggest.shortestSide;
              return GestureDetector(
                onTapDown: onHouseTap == null
                    ? null
                    : (details) {
                        final houseNum = _hitTestHouse(details.localPosition, s);
                        if (houseNum != null) onHouseTap!(houseNum);
                      },
                child: Semantics(
                  label: '${chart.title} North Indian Diamond Chart',
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: _NorthIndianGeometryPainter(
                          borderStroke: borderStroke,
                          ringStroke: ringStroke,
                          canvasBg: canvasBg,
                          highlightColor: highlightColor,
                          selectedHouseNumber: selectedHouseNumber,
                          housePolygons: _housePolygons,
                        ),
                      ),
                      // Center sacred "ॐ" glyph inside medallion
                      Center(
                        child: Text(
                          'ॐ',
                          style: TextStyle(
                            fontSize: (s * 0.095).clamp(24.0, 44.0),
                            fontWeight: FontWeight.w600,
                            color: borderStroke,
                            height: 1.0,
                          ),
                        ),
                      ),
                      // House 1 "▲ Asc" marker
                      Positioned(
                        left: s * 0.36,
                        width: s * 0.28,
                        top: s * 0.048,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomPaint(
                              size: Size(s * 0.032, s * 0.022),
                              painter: _TriangleMarkerPainter(color: borderStroke),
                            ),
                            SizedBox(height: s * 0.008),
                            Text(
                              chart.chartCode == 'D9' ? 'D9 Asc' : 'Asc',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Alata',
                                fontSize: (s * 0.038).clamp(11.0, 16.0),
                                fontWeight: FontWeight.w600,
                                color: planetColor,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Rashi numbers & planets for each house
                      for (var i = 0; i < chart.houses.length; i++) ...[
                        _buildRashiLabel(
                          size: s,
                          house: chart.houses[i],
                          anchor: _rashiNumberAnchors[i],
                          color: rashiColor,
                        ),
                        if (chart.houses[i].planets.isNotEmpty)
                          _buildPlanetBlock(
                            size: s,
                            house: chart.houses[i],
                            anchor: _planetAnchors[i],
                            maxWidthNorm: _planetMaxWidths[i],
                            color: planetColor,
                          ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRashiLabel({
    required double size,
    required KundaliHouseInfo house,
    required Offset anchor,
    required Color color,
  }) {
    final boxW = size * 0.09;
    final boxH = size * 0.06;
    return Positioned(
      left: anchor.dx * size - boxW / 2,
      top: anchor.dy * size - boxH / 2,
      width: boxW,
      height: boxH,
      child: IgnorePointer(
        child: Center(
          child: Text(
            '${house.rashiNumber}',
            style: TextStyle(
              fontFamily: 'Red Hat Mono',
              fontSize: (size * 0.034).clamp(10.5, 15.0),
              fontWeight: FontWeight.w600,
              color: color,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanetBlock({
    required double size,
    required KundaliHouseInfo house,
    required Offset anchor,
    required double maxWidthNorm,
    required Color color,
  }) {
    final w = size * maxWidthNorm;
    final count = house.planets.length;
    final baseFont = (size * (count >= 4 ? 0.025 : 0.031)).clamp(8.5, 13.5);
    final tags = house.planets
        .map(
          (p) => p.chartTag(
            includeDegrees: showDegrees && count <= 3,
            showStatus: showRetrogradeAndCombust,
          ),
        )
        .toList();

    return Positioned(
      left: anchor.dx * size - w / 2,
      top: anchor.dy * size - (size * 0.085),
      width: w,
      height: size * 0.17,
      child: IgnorePointer(
        child: Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 1.5,
            children: tags.map((tag) {
              return Text(
                tag,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Alata',
                  fontSize: baseFont,
                  fontWeight: FontWeight.w500,
                  color: color,
                  height: 1.15,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _TriangleMarkerPainter extends CustomPainter {
  final Color color;
  const _TriangleMarkerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TriangleMarkerPainter old) => old.color != color;
}

class _NorthIndianGeometryPainter extends CustomPainter {
  final Color borderStroke;
  final Color ringStroke;
  final Color canvasBg;
  final Color highlightColor;
  final int? selectedHouseNumber;
  final List<List<Offset>> housePolygons;

  const _NorthIndianGeometryPainter({
    required this.borderStroke,
    required this.ringStroke,
    required this.canvasBg,
    required this.highlightColor,
    required this.selectedHouseNumber,
    required this.housePolygons,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(0, 0, s, s);
    final rRect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.036));

    // Background rounded square fill
    canvas.drawRRect(
      rRect,
      Paint()
        ..color = canvasBg
        ..style = PaintingStyle.fill,
    );

    canvas.save();
    canvas.clipRRect(rRect);

    // Optional tapped house highlight
    if (selectedHouseNumber != null &&
        selectedHouseNumber! >= 1 &&
        selectedHouseNumber! <= 12) {
      final poly = housePolygons[selectedHouseNumber! - 1];
      final hPath = Path()..moveTo(poly[0].dx * s, poly[0].dy * s);
      for (var i = 1; i < poly.length; i++) {
        hPath.lineTo(poly[i].dx * s, poly[i].dy * s);
      }
      hPath.close();
      canvas.drawPath(
        hPath,
        Paint()
          ..color = highlightColor
          ..style = PaintingStyle.fill,
      );
    }

    // Center medallion radius
    final center = Offset(s / 2, s / 2);
    final medallionRadius = s * 0.145;

    // Draw diagonals & diamond lines masked out of central medallion so `ॐ` sits unobstructed
    canvas.save();
    final outerAndInnerMask = Path()
      ..addRect(rect)
      ..addOval(Rect.fromCircle(center: center, radius: medallionRadius * 0.96))
      ..fillType = PathFillType.evenOdd;
    canvas.clipPath(outerAndInnerMask);

    final linePaint = Paint()
      ..color = borderStroke
      ..strokeWidth = (s * 0.0042).clamp(1.2, 2.0)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    // Corner-to-corner X diagonals
    canvas.drawLine(Offset.zero, Offset(s, s), linePaint);
    canvas.drawLine(Offset(s, 0), Offset(0, s), linePaint);

    // Inner mid-edge diamond
    final diamond = Path()
      ..moveTo(s / 2, 0)
      ..lineTo(0, s / 2)
      ..lineTo(s / 2, s)
      ..lineTo(s, s / 2)
      ..close();
    canvas.drawPath(diamond, linePaint);

    canvas.restore(); // remove medallion clip

    // Central circular ring
    canvas.drawCircle(
      center,
      medallionRadius,
      Paint()
        ..color = ringStroke
        ..strokeWidth = 1.1
        ..style = PaintingStyle.stroke,
    );

    // Four 4-point sparkles on central ring (N, E, S, W)
    final starRadius = s * 0.022;
    _drawFourPointStar(canvas, Offset(center.dx, center.dy - medallionRadius), starRadius, borderStroke);
    _drawFourPointStar(canvas, Offset(center.dx + medallionRadius, center.dy), starRadius, borderStroke);
    _drawFourPointStar(canvas, Offset(center.dx, center.dy + medallionRadius), starRadius, borderStroke);
    _drawFourPointStar(canvas, Offset(center.dx - medallionRadius, center.dy), starRadius, borderStroke);

    canvas.restore(); // remove rRect clip

    // Outer rounded purple border
    canvas.drawRRect(
      rRect,
      Paint()
        ..color = borderStroke
        ..strokeWidth = (s * 0.0048).clamp(1.4, 2.2)
        ..style = PaintingStyle.stroke,
    );

    // Left and right outer border sparkles matching reference image
    final edgeStarRadius = s * 0.026;
    _drawFourPointStar(canvas, Offset(0, s / 2), edgeStarRadius, borderStroke);
    _drawFourPointStar(canvas, Offset(s, s / 2), edgeStarRadius, borderStroke);
  }

  static void _drawFourPointStar(
    Canvas canvas,
    Offset c,
    double radius,
    Color color,
  ) {
    final inner = radius * 0.30;
    final path = Path()..moveTo(c.dx, c.dy - radius);
    for (var i = 0; i < 4; i++) {
      final a1 = (i * 90.0 - 45.0) * math.pi / 180.0;
      final a2 = ((i + 1) * 90.0 - 90.0) * math.pi / 180.0;
      path.lineTo(c.dx + inner * math.cos(a1), c.dy + inner * math.sin(a1));
      path.lineTo(c.dx + radius * math.cos(a2), c.dy + radius * math.sin(a2));
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _NorthIndianGeometryPainter old) {
    return old.borderStroke != borderStroke ||
        old.ringStroke != ringStroke ||
        old.canvasBg != canvasBg ||
        old.selectedHouseNumber != selectedHouseNumber;
  }
}
