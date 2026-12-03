import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'vf_constants.dart';

// Returns the viewfinder rect in canvas coordinates for this frame.
Rect vfRect(Size size, double offset) => Rect.fromLTRB(
      size.width * kVfLeft,
      size.height * (kVfTop + offset),
      size.width * kVfRight,
      size.height * (kVfBottom + offset),
    );

CustomPainter getPainter(String guideId, double offset) {
  switch (guideId) {
    case 'rule_of_thirds':
      return RuleOfThirdsPainter(offset: offset);
    case 'leading_lines':
      return LeadingLinesPainter(offset: offset);
    case 'diagonal_lines':
      return DiagonalLinesPainter(offset: offset);
    case 'negative_space':
      return NegativeSpacePainter(offset: offset);
    case 'frame_within_frame':
      return FrameWithinFramePainter(offset: offset);
    case 'foreground_depth':
      return ForegroundDepthPainter(offset: offset);
    case 'triangular':
      return TriangularPainter(offset: offset);
    case 'symmetry':
      return SymmetryPainter(offset: offset);
    case 'fill_the_frame':
      return FillTheFramePainter(offset: offset);
    case 'rule_of_odds':
      return RuleOfOddsPainter(offset: offset);
    case 'phi_grid':
      return PhiGridPainter(offset: offset);
    case 'golden_spiral':
      return GoldenSpiralPainter(offset: offset);
    default:
      return RuleOfThirdsPainter(offset: offset);
  }
}

// ─── shared drawing helpers ─────────────────────────────────────────────────

void _line(Canvas c, Offset a, Offset b, {double alpha = 0.85, double width = 1.5}) {
  c.drawLine(a, b, Paint()
    ..color = Colors.black.withValues(alpha: 0.35)
    ..strokeWidth = width + 1.5);
  c.drawLine(a, b, Paint()
    ..color = Colors.white.withValues(alpha: alpha)
    ..strokeWidth = width);
}

void _dot(Canvas c, Offset p, {double r = 4}) {
  c.drawCircle(p, r + 1, Paint()..color = Colors.black.withValues(alpha: 0.35));
  c.drawCircle(p, r, Paint()..color = Colors.white.withValues(alpha: 0.9));
}

void _border(Canvas c, Rect r) {
  c.drawRect(
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.25),
  );
}

void _dashed(Canvas c, Offset a, Offset b,
    {double alpha = 0.8, double width = 1.5, double dash = 12, double gap = 7}) {
  final dx = b.dx - a.dx;
  final dy = b.dy - a.dy;
  final total = math.sqrt(dx * dx + dy * dy);
  final ux = dx / total;
  final uy = dy / total;
  double d = 0;
  bool draw = true;
  while (d < total) {
    final seg = draw ? dash : gap;
    final end = math.min(d + seg, total);
    if (draw) {
      final pa = Offset(a.dx + ux * d, a.dy + uy * d);
      final pb = Offset(a.dx + ux * end, a.dy + uy * end);
      _line(c, pa, pb, alpha: alpha, width: width);
    }
    d += seg;
    draw = !draw;
  }
}

void _path(Canvas c, Path p, {double alpha = 0.80, double width = 2.0}) {
  c.drawPath(p, Paint()
    ..color = Colors.black.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width + 1.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round);
  c.drawPath(p, Paint()
    ..color = Colors.white.withValues(alpha: alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round);
}

// ─── 1. Rule of Thirds ──────────────────────────────────────────────────────

class RuleOfThirdsPainter extends CustomPainter {
  final double offset;
  const RuleOfThirdsPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final xs = [vf.left + vf.width / 3, vf.left + 2 * vf.width / 3];
    final ys = [vf.top + vf.height / 3, vf.top + 2 * vf.height / 3];

    for (final x in xs) {
      _line(canvas, Offset(x, vf.top), Offset(x, vf.bottom));
    }
    for (final y in ys) {
      _line(canvas, Offset(vf.left, y), Offset(vf.right, y));
    }
    _border(canvas, vf);
    for (final x in xs) {
      for (final y in ys) {
        _dot(canvas, Offset(x, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant RuleOfThirdsPainter old) => old.offset != offset;
}

// ─── 2. Leading Lines ───────────────────────────────────────────────────────

class LeadingLinesPainter extends CustomPainter {
  final double offset;
  const LeadingLinesPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Three lines converging from the bottom edge to an upper subject zone.
    final dest = Offset(vf.left + W * 0.50, vf.top + H * 0.18);
    final sources = [
      Offset(vf.left + W * 0.08, vf.bottom),
      Offset(vf.left + W * 0.50, vf.bottom),
      Offset(vf.left + W * 0.92, vf.bottom),
    ];

    for (final src in sources) {
      _dashed(canvas, src, dest);
    }
    _border(canvas, vf);
    _dot(canvas, dest, r: 6); // subject zone
  }

  @override
  bool shouldRepaint(covariant LeadingLinesPainter old) => old.offset != offset;
}

// ─── 3. Diagonal Lines ──────────────────────────────────────────────────────

class DiagonalLinesPainter extends CustomPainter {
  final double offset;
  const DiagonalLinesPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);

    // Primary: bottom-left → top-right (bold, high contrast)
    _line(canvas, Offset(vf.left, vf.bottom), Offset(vf.right, vf.top), width: 2.0);
    // Secondary: bottom-right → top-left (lighter)
    _line(canvas, Offset(vf.right, vf.bottom), Offset(vf.left, vf.top),
        alpha: 0.45, width: 1.5);
    _border(canvas, vf);
  }

  @override
  bool shouldRepaint(covariant DiagonalLinesPainter old) => old.offset != offset;
}

// ─── 4. Negative Space ──────────────────────────────────────────────────────

class NegativeSpacePainter extends CustomPainter {
  final double offset;
  const NegativeSpacePainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Very faint thirds grid — context, not focus.
    final xs = [vf.left + W / 3, vf.left + 2 * W / 3];
    final ys = [vf.top + H / 3, vf.top + 2 * H / 3];
    for (final x in xs) {
      _line(canvas, Offset(x, vf.top), Offset(x, vf.bottom), alpha: 0.22, width: 1.0);
    }
    for (final y in ys) {
      _line(canvas, Offset(vf.left, y), Offset(vf.right, y), alpha: 0.22, width: 1.0);
    }

    // Highlight one power point — the subject goes here; everything else is empty.
    final subjectPt = Offset(vf.left + W / 3, vf.top + 2 * H / 3); // lower-left power point
    canvas.drawCircle(subjectPt, 20,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill);
    _dot(canvas, subjectPt, r: 6);

    _border(canvas, vf);
  }

  @override
  bool shouldRepaint(covariant NegativeSpacePainter old) => old.offset != offset;
}

// ─── 5. Frame Within a Frame ────────────────────────────────────────────────

class FrameWithinFramePainter extends CustomPainter {
  final double offset;
  const FrameWithinFramePainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Inset rectangle representing the "inner frame" to find in the scene.
    final inset = Rect.fromLTRB(
      vf.left + W * 0.18,
      vf.top + H * 0.18,
      vf.right - W * 0.18,
      vf.bottom - H * 0.18,
    );

    // Outer border (the actual viewfinder edge)
    _border(canvas, vf);

    // Inner frame: dashed border
    final dashPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dashLen = 10.0;
    const gapLen = 6.0;

    void dashedRect(Rect r) {
      for (final seg in [
        [r.topLeft, r.topRight],
        [r.topRight, r.bottomRight],
        [r.bottomRight, r.bottomLeft],
        [r.bottomLeft, r.topLeft],
      ]) {
        _dashed(canvas, seg[0], seg[1],
            alpha: 0.72, width: 1.5, dash: dashLen, gap: gapLen);
      }
    }

    dashedRect(inset);

    // Corner brackets on the inner frame — the "frame" the user should create.
    final bLen = W * 0.07;
    for (final corner in [inset.topLeft, inset.topRight, inset.bottomLeft, inset.bottomRight]) {
      final sx = corner == inset.topLeft || corner == inset.bottomLeft ? 1.0 : -1.0;
      final sy = corner == inset.topLeft || corner == inset.topRight ? 1.0 : -1.0;
      _line(canvas, corner, Offset(corner.dx + sx * bLen, corner.dy), width: 2.0);
      _line(canvas, corner, Offset(corner.dx, corner.dy + sy * bLen), width: 2.0);
    }

    // Subject dot at centre.
    _dot(canvas, inset.center, r: 4);
  }

  @override
  bool shouldRepaint(covariant FrameWithinFramePainter old) => old.offset != offset;
}

// ─── 6. Foreground / Depth ──────────────────────────────────────────────────

class ForegroundDepthPainter extends CustomPainter {
  final double offset;
  const ForegroundDepthPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final H = vf.height;

    // Tinted horizontal bands: warm foreground, neutral mid, cool background.
    final bands = [
      (Rect.fromLTRB(vf.left, vf.top + H * 2 / 3, vf.right, vf.bottom),
          Colors.orange.withValues(alpha: 0.10)), // foreground
      (Rect.fromLTRB(vf.left, vf.top + H / 3, vf.right, vf.top + H * 2 / 3),
          Colors.white.withValues(alpha: 0.05)), // midground
      (Rect.fromLTRB(vf.left, vf.top, vf.right, vf.top + H / 3),
          Colors.blue.withValues(alpha: 0.08)), // background
    ];
    for (final (rect, color) in bands) {
      canvas.drawRect(rect, Paint()..color = color);
    }

    // Separator lines at 1/3 and 2/3.
    _dashed(canvas, Offset(vf.left, vf.top + H / 3), Offset(vf.right, vf.top + H / 3),
        alpha: 0.65, width: 1.2, dash: 14, gap: 6);
    _dashed(canvas, Offset(vf.left, vf.top + H * 2 / 3), Offset(vf.right, vf.top + H * 2 / 3),
        alpha: 0.65, width: 1.2, dash: 14, gap: 6);

    _border(canvas, vf);
  }

  @override
  bool shouldRepaint(covariant ForegroundDepthPainter old) => old.offset != offset;
}

// ─── 7. Triangular Composition ──────────────────────────────────────────────

class TriangularPainter extends CustomPainter {
  final double offset;
  const TriangularPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Scalene triangle — asymmetric for visual interest.
    final v1 = Offset(vf.left + W * 0.50, vf.top + H * 0.18); // apex
    final v2 = Offset(vf.left + W * 0.14, vf.top + H * 0.82); // lower-left
    final v3 = Offset(vf.left + W * 0.82, vf.top + H * 0.72); // lower-right

    _line(canvas, v1, v2);
    _line(canvas, v2, v3);
    _line(canvas, v3, v1);

    _border(canvas, vf);
    _dot(canvas, v1);
    _dot(canvas, v2);
    _dot(canvas, v3);
  }

  @override
  bool shouldRepaint(covariant TriangularPainter old) => old.offset != offset;
}

// ─── 8. Symmetry / Reflection ───────────────────────────────────────────────

class SymmetryPainter extends CustomPainter {
  final double offset;
  const SymmetryPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final cx = vf.left + vf.width / 2;
    final cy = vf.top + vf.height / 2;

    // Vertical centre line (bilateral symmetry — buildings, corridors).
    _line(canvas, Offset(cx, vf.top), Offset(cx, vf.bottom), width: 2.0);

    // Horizontal centre line (reflections in water) — slightly lighter.
    _dashed(canvas, Offset(vf.left, cy), Offset(vf.right, cy),
        alpha: 0.60, width: 1.5, dash: 16, gap: 8);

    _border(canvas, vf);
  }

  @override
  bool shouldRepaint(covariant SymmetryPainter old) => old.offset != offset;
}

// ─── 9. Fill the Frame ──────────────────────────────────────────────────────

class FillTheFramePainter extends CustomPainter {
  final double offset;
  const FillTheFramePainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final bLen = vf.width * 0.12; // bracket arm length

    // L-shaped corner brackets pointing INWARD — subject should touch these.
    for (final corner in [vf.topLeft, vf.topRight, vf.bottomLeft, vf.bottomRight]) {
      final sx = (corner == vf.topLeft || corner == vf.bottomLeft) ? 1.0 : -1.0;
      final sy = (corner == vf.topLeft || corner == vf.topRight) ? 1.0 : -1.0;
      _line(canvas, corner, Offset(corner.dx + sx * bLen, corner.dy), width: 2.5);
      _line(canvas, corner, Offset(corner.dx, corner.dy + sy * bLen), width: 2.5);
    }

    // Subtle diagonal arrows from centre toward each corner to emphasise "fill".
    final centre = vf.center;
    for (final corner in [vf.topLeft, vf.topRight, vf.bottomLeft, vf.bottomRight]) {
      final dx = corner.dx - centre.dx;
      final dy = corner.dy - centre.dy;
      final len = math.sqrt(dx * dx + dy * dy);
      // Arrow from 40% to 75% of the way from centre to corner
      final pa = Offset(centre.dx + dx * 0.40, centre.dy + dy * 0.40);
      final pb = Offset(centre.dx + dx * 0.75, centre.dy + dy * 0.75);
      _line(canvas, pa, pb, alpha: 0.30, width: 1.0);
    }
  }

  @override
  bool shouldRepaint(covariant FillTheFramePainter old) => old.offset != offset;
}

// ─── 10. Rule of Odds ───────────────────────────────────────────────────────

class RuleOfOddsPainter extends CustomPainter {
  final double offset;
  const RuleOfOddsPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Three circles in an asymmetric triangle arrangement.
    final pts = [
      Offset(vf.left + W * 0.28, vf.top + H * 0.28),
      Offset(vf.left + W * 0.72, vf.top + H * 0.35),
      Offset(vf.left + W * 0.45, vf.top + H * 0.74),
    ];

    // Connecting lines (faint) to show the triangular grouping.
    _line(canvas, pts[0], pts[1], alpha: 0.30, width: 1.0);
    _line(canvas, pts[1], pts[2], alpha: 0.30, width: 1.0);
    _line(canvas, pts[2], pts[0], alpha: 0.30, width: 1.0);

    // Circles for each subject position.
    for (final p in pts) {
      canvas.drawCircle(p, 22,
          Paint()
            ..color = Colors.black.withValues(alpha: 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0);
      canvas.drawCircle(p, 22,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.60)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
      _dot(canvas, p, r: 4);
    }

    _border(canvas, vf);
  }

  @override
  bool shouldRepaint(covariant RuleOfOddsPainter old) => old.offset != offset;
}

// ─── 11. Phi Grid ───────────────────────────────────────────────────────────

class PhiGridPainter extends CustomPainter {
  final double offset;
  const PhiGridPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Phi lines at 38.2% and 61.8% instead of 33% and 67%.
    final xs = [vf.left + W * 0.382, vf.left + W * 0.618];
    final ys = [vf.top + H * 0.382, vf.top + H * 0.618];

    for (final x in xs) {
      _line(canvas, Offset(x, vf.top), Offset(x, vf.bottom));
    }
    for (final y in ys) {
      _line(canvas, Offset(vf.left, y), Offset(vf.right, y));
    }
    _border(canvas, vf);
    for (final x in xs) {
      for (final y in ys) {
        _dot(canvas, Offset(x, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant PhiGridPainter old) => old.offset != offset;
}

// ─── 12. Golden Spiral ──────────────────────────────────────────────────────

class GoldenSpiralPainter extends CustomPainter {
  final double offset;
  const GoldenSpiralPainter({this.offset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final vf = vfRect(size, offset);
    final W = vf.width;
    final H = vf.height;

    // Eye (tight end of spiral) at the lower-right phi intersection.
    final cx = vf.left + W * 0.618;
    final cy = vf.top + H * 0.618;

    // Growth factor: radius multiplies by phi each quarter turn.
    const b = 0.3063; // ln(1.618) / (pi/2)

    // Max radius: distance from eye to farthest viewfinder corner (top-left).
    final maxR = math.sqrt(math.pow(cx - vf.left, 2) + math.pow(cy - vf.top, 2));

    // Build the spiral path — from tight end outward.
    const startTheta = -3.5 * math.pi;
    const endTheta = 0.3;
    const steps = 250;

    final path = Path();
    bool first = true;
    for (int i = 0; i <= steps; i++) {
      final theta = startTheta + (endTheta - startTheta) * i / steps;
      final r = maxR * math.exp(b * theta);
      final x = cx + r * math.cos(theta);
      final y = cy - r * math.sin(theta); // flip y for canvas coordinates
      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw clipped to the viewfinder.
    canvas.save();
    canvas.clipRect(vf);
    _path(canvas, path, alpha: 0.82, width: 2.0);
    canvas.restore();

    // Eye dot.
    _dot(canvas, Offset(cx, cy), r: 5);
    _border(canvas, vf);
  }

  @override
  bool shouldRepaint(covariant GoldenSpiralPainter old) => old.offset != offset;
}
