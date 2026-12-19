import 'dart:math' as math;

/// A point in photo pixels.
class Pt {
  final double x;
  final double y;

  const Pt(this.x, this.y);

  @override
  String toString() => 'Pt($x, $y)';
}

/// Why the paper can't be used to measure the foot (US-045).
enum PaperProblem { none, touchesEdge, badShape }

/// Shoe sizes for one foot length (US-045).
///
/// When [isChild] is true, [uk] and [us] are children's sizes and there is no
/// separate women's size. Otherwise [us] is the men's size.
class ShoeSizes {
  final double eu;
  final double uk;
  final double us;
  final double? usWomen;
  final bool isChild;

  const ShoeSizes({required this.eu, required this.uk, required this.us, this.usWomen, this.isChild = false});
}

/// Foot length from a photo of a foot on A4 paper (US-045).
///
/// The person taps the four corners of the paper, then their heel and the tip
/// of their longest toe. A4 is always 21.0 x 29.7 cm, so the four corners give
/// a perspective map (homography) from the photo to real centimetres on the
/// floor. The heel and toe are mapped through it and their distance is the
/// foot length. This works even when the photo is taken at a slight angle.
class FootGeometry {
  FootGeometry._();

  static const double paperShortCm = 21.0;
  static const double paperLongCm = 29.7;

  /// A corner closer than this share of the photo's width or height to its
  /// edge probably means the paper runs off the photo.
  static const double edgeMargin = 0.03;

  /// Puts four tapped corners in order: top-left, top-right, bottom-right,
  /// bottom-left, whatever order they were tapped in.
  static List<Pt> orderCorners(List<Pt> c) {
    final cx = c.fold<double>(0, (s, p) => s + p.x) / c.length;
    final cy = c.fold<double>(0, (s, p) => s + p.y) / c.length;
    final sorted = [...c]..sort((a, b) => math.atan2(a.y - cy, a.x - cx).compareTo(math.atan2(b.y - cy, b.x - cx)));
    // Angles run clockwise on screen (y points down). Start from the corner with
    // the smallest x + y, which is the top-left.
    var start = 0;
    for (var i = 1; i < 4; i++) {
      if (sorted[i].x + sorted[i].y < sorted[start].x + sorted[start].y) start = i;
    }
    return [for (var i = 0; i < 4; i++) sorted[(start + i) % 4]];
  }

  /// Checks the paper before measuring: all corners away from the photo edge,
  /// and the four points forming a real four-sided shape.
  static PaperProblem checkPaper(List<Pt> corners, {required double width, required double height}) {
    for (final p in corners) {
      if (p.x < width * edgeMargin ||
          p.y < height * edgeMargin ||
          p.x > width * (1 - edgeMargin) ||
          p.y > height * (1 - edgeMargin)) {
        return PaperProblem.touchesEdge;
      }
    }
    final o = orderCorners(corners);
    // Every turn around the shape must go the same way (convex), and the area
    // must be a sensible part of the photo.
    double cross(Pt a, Pt b, Pt c) => (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
    final signs = [for (var i = 0; i < 4; i++) cross(o[i], o[(i + 1) % 4], o[(i + 2) % 4]).sign];
    if (signs.any((s) => s != signs.first || s == 0)) return PaperProblem.badShape;
    var area = 0.0;
    for (var i = 0; i < 4; i++) {
      area += o[i].x * o[(i + 1) % 4].y - o[(i + 1) % 4].x * o[i].y;
    }
    if (area.abs() / 2 < width * height * 0.02) return PaperProblem.badShape;
    return PaperProblem.none;
  }

  /// The 3 x 3 perspective map from photo pixels to paper centimetres, as 8
  /// numbers (the ninth is 1). Solving 8 equations is constant work: O(1).
  static List<double> paperMap(List<Pt> corners) {
    final o = orderCorners(corners);
    double len(Pt a, Pt b) => math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
    final across = (len(o[0], o[1]) + len(o[3], o[2])) / 2;
    final down = (len(o[0], o[3]) + len(o[1], o[2])) / 2;
    // The longer side of the paper in the photo is the 29.7 cm side.
    final w = across >= down ? paperLongCm : paperShortCm;
    final h = across >= down ? paperShortCm : paperLongCm;
    final targets = [const Pt(0, 0), Pt(w, 0), Pt(w, h), Pt(0, h)];

    final a = List.generate(8, (_) => List<double>.filled(9, 0));
    for (var i = 0; i < 4; i++) {
      final s = o[i];
      final t = targets[i];
      a[2 * i] = [s.x, s.y, 1, 0, 0, 0, -s.x * t.x, -s.y * t.x, t.x];
      a[2 * i + 1] = [0, 0, 0, s.x, s.y, 1, -s.x * t.y, -s.y * t.y, t.y];
    }
    // Gaussian elimination with partial pivoting.
    for (var col = 0; col < 8; col++) {
      var pivot = col;
      for (var r = col + 1; r < 8; r++) {
        if (a[r][col].abs() > a[pivot][col].abs()) pivot = r;
      }
      final tmp = a[col];
      a[col] = a[pivot];
      a[pivot] = tmp;
      final d = a[col][col];
      if (d.abs() < 1e-12) throw StateError('Corners do not form a sheet of paper');
      for (var k = col; k < 9; k++) {
        a[col][k] /= d;
      }
      for (var r = 0; r < 8; r++) {
        if (r == col) continue;
        final f = a[r][col];
        if (f == 0) continue;
        for (var k = col; k < 9; k++) {
          a[r][k] -= f * a[col][k];
        }
      }
    }
    return [for (var r = 0; r < 8; r++) a[r][8]];
  }

  static Pt apply(List<double> h, Pt p) {
    final d = h[6] * p.x + h[7] * p.y + 1;
    return Pt((h[0] * p.x + h[1] * p.y + h[2]) / d, (h[3] * p.x + h[4] * p.y + h[5]) / d);
  }

  /// Heel to toe in cm, rounded to the nearest millimetre.
  static double footLengthCm(List<Pt> corners, Pt heel, Pt toe) {
    final h = paperMap(corners);
    final a = apply(h, heel);
    final b = apply(h, toe);
    final cm = math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
    return (cm * 10).roundToDouble() / 10;
  }

  /// A believable adult or child foot. Anything else means a tap was off.
  static bool isFootLengthValid(double cm) => cm >= 10 && cm <= 35;

  static double _half(double v) => (v * 2).roundToDouble() / 2;

  /// Shoe sizes from foot length. Shoes are about 1.5 cm longer than the foot.
  /// EU: 1.5 x shoe length in cm (Paris points), whole sizes.
  /// UK: 3 x shoe length in inches, minus 25, half sizes.
  /// US: men's is UK + 1, women's is UK + 2.
  /// Below adult UK 1 the children's scale is used. It runs up to 13.5 and then
  /// starts again at adult 1, so a child's size is the adult number plus 13.
  static ShoeSizes shoeSizes(double footCm) {
    final shoeCm = footCm + 1.5;
    final uk = _half(shoeCm / 2.54 * 3 - 25);
    final eu = (shoeCm * 1.5).roundToDouble();
    if (uk < 1) {
      final us = uk + 1;
      return ShoeSizes(eu: eu, uk: uk + 13, us: us < 1 ? us + 13 : us, isChild: true);
    }
    return ShoeSizes(eu: eu, uk: uk, us: uk + 1, usWomen: uk + 2);
  }

  /// "41" or "7.5", without a needless ".0".
  static String sizeText(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
