import 'dart:math' as math;

import '../models/measurements.dart';

/// A point in 3D, in centimetres. y goes up from the floor, x to the
/// avatar's left and z towards the viewer.
class Vec3 {
  final double x;
  final double y;
  final double z;

  const Vec3(this.x, this.y, this.z);

  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);

  Vec3 cross(Vec3 o) => Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;

  double get length => math.sqrt(x * x + y * y + z * z);
}

/// Which colour a triangle is painted with.
enum MeshPart { skin, hair }

/// The body sizes an avatar is built from (US-069). Girths and lengths in cm.
class AvatarShape {
  final double heightCm;
  final double chest;
  final double waist;
  final double hip;
  final double shoulder;
  final double inseam;

  const AvatarShape({
    required this.heightCm,
    required this.chest,
    required this.waist,
    required this.hip,
    required this.shoulder,
    required this.inseam,
  });

  factory AvatarShape.from(Measurements m, int heightCm) => AvatarShape(
        heightCm: heightCm.toDouble(),
        chest: m.chest,
        waist: m.waist,
        hip: m.hip,
        shoulder: m.shoulder,
        inseam: m.inseam,
      );
}

/// Hair styles for the avatar (US-071 AC3).
enum HairStyle { none, short, long, bun }

/// A faceless 3D body built on the phone from the measurements (US-069,
/// US-071 AC1). There is no model file to download: the body is a set of
/// rings, one ellipse per height, whose distance round matches the measured
/// girth, joined into triangles.
///
/// Building it is O(rings x segments), about 2,500 triangles, which takes a
/// few milliseconds; drawing it turns those triangles each frame.
class AvatarMesh {
  final List<Vec3> points;

  /// Three indexes into [points] per triangle.
  final List<int> triangles;

  /// The part each triangle belongs to, so hair can be coloured apart.
  final List<MeshPart> parts;

  /// US-072: a ring of points round the body at the chest, waist and hip.
  final Map<String, List<Vec3>> rings;
  final double heightCm;

  const AvatarMesh._(this.points, this.triangles, this.parts, this.rings, this.heightCm);

  int get triangleCount => triangles.length ~/ 3;

  static const int _segments = 20;

  /// The semi-axes (half width, half depth) of an ellipse with the given
  /// distance round it, when the depth is [depthRatio] of the width.
  /// Ramanujan's formula for the perimeter, solved for the width: O(1).
  static (double, double) ellipseFor(double girth, double depthRatio) {
    final k = depthRatio;
    final factor = math.pi * (3 * (1 + k) - math.sqrt((3 + k) * (1 + 3 * k)));
    final a = girth / factor;
    return (a, a * k);
  }

  /// The distance round an ellipse with semi-axes [a] and [b]. Used by tests.
  static double perimeter(double a, double b) =>
      math.pi * (3 * (a + b) - math.sqrt((3 * a + b) * (a + 3 * b)));

  static AvatarMesh build(AvatarShape s, {HairStyle hair = HairStyle.short}) {
    final b = _Builder();
    final h = s.heightCm;
    final crotch = s.inseam.clamp(h * 0.38, h * 0.52).toDouble();
    final hipY = crotch + h * 0.05;
    final waistY = h * 0.62;
    final chestY = h * 0.72;
    final shoulderY = h * 0.815;
    final neckY = h * 0.855;

    // Torso, from the crotch up to the neck.
    final shoulderHalf = (s.shoulder / 2).clamp(12.0, 30.0).toDouble();
    final torso = <_Ring>[
      _Ring.girth(crotch, s.hip * 0.9, 0.72),
      _Ring.girth(hipY, s.hip, 0.72),
      _Ring.girth((hipY + waistY) / 2, (s.hip + s.waist) / 2, 0.7),
      _Ring.girth(waistY, s.waist, 0.7),
      _Ring.girth((waistY + chestY) / 2, (s.waist + s.chest) / 2, 0.68),
      _Ring.girth(chestY, s.chest, 0.66),
      _Ring.girth(h * 0.765, s.chest * 0.98, 0.6),
      _Ring(shoulderY, shoulderHalf, shoulderHalf * 0.42),
      _Ring.girth(neckY, s.chest * 0.37, 0.9),
    ];
    b.tube(torso, 0, 0, MeshPart.skin, capBottom: true);

    // Neck up into the head.
    final neckTop = h * 0.885;
    final (na, nb) = ellipseFor(s.chest * 0.37, 0.9);
    b.tube([_Ring(neckY, na, nb), _Ring(neckTop, na * 0.95, nb * 0.95)], 0, 0, MeshPart.skin);

    // Head: a smooth egg with no face (US-071 AC1).
    final headCentre = Vec3(0, h * 0.935, 0.8);
    final headR = Vec3(h * 0.05, h * 0.065, h * 0.058);
    b.ellipsoid(headCentre, headR, MeshPart.skin);
    _addHair(b, hair, headCentre, headR, shoulderY);

    // Legs: thigh, knee, calf and ankle on each side.
    final legX = math.max(4.0, s.hip / (2 * math.pi) * 0.5);
    for (final side in const [-1.0, 1.0]) {
      final x = side * legX;
      b.tube([
        _Ring.girth(crotch + h * 0.02, s.hip * 0.58, 0.95),
        _Ring.girth(crotch - h * 0.08, s.hip * 0.5, 0.95),
        _Ring.girth(h * 0.29, s.hip * 0.37, 0.95),
        _Ring.girth(h * 0.2, s.hip * 0.38, 0.95),
        _Ring.girth(h * 0.06, s.hip * 0.23, 0.95),
        _Ring.girth(h * 0.015, s.hip * 0.25, 1.6),
      ].reversed.toList(), x, 1.5, MeshPart.skin, capBottom: true, capTop: true);
    }

    // Arms hang a little away from the body, down to the hands.
    final armTop = shoulderHalf - 3;
    for (final side in const [-1.0, 1.0]) {
      final rings = [
        _Ring.girth(h * 0.48, s.chest * 0.17, 0.9),
        _Ring.girth(h * 0.55, s.chest * 0.2, 0.9),
        _Ring.girth(h * 0.64, s.chest * 0.25, 0.9),
        _Ring.girth(h * 0.74, s.chest * 0.3, 0.9),
        _Ring.girth(shoulderY - 1, s.chest * 0.3, 0.9),
      ];
      b.armTube(rings, side, armTop, MeshPart.skin);
      final hand = Vec3(side * (armTop + h * 0.035), h * 0.445, 0);
      b.ellipsoid(hand, Vec3(h * 0.018, h * 0.045, h * 0.012), MeshPart.skin, stacks: 6, slices: 10);
    }

    // US-072: rings slightly outside the body so they show on top of it.
    final rings = <String, List<Vec3>>{
      'chest': _ringPoints(chestY, s.chest * 1.04, 0.66),
      'waist': _ringPoints(waistY, s.waist * 1.04, 0.7),
      'hip': _ringPoints(hipY, s.hip * 1.04, 0.72),
    };
    return AvatarMesh._(b.points, b.triangles, b.parts, rings, h);
  }

  static List<Vec3> _ringPoints(double y, double girth, double ratio) {
    final (a, bz) = ellipseFor(girth, ratio);
    return [
      for (var i = 0; i < 48; i++)
        Vec3(a * math.cos(2 * math.pi * i / 48), y, bz * math.sin(2 * math.pi * i / 48)),
    ];
  }

  static void _addHair(_Builder b, HairStyle hair, Vec3 c, Vec3 r, double shoulderY) {
    if (hair == HairStyle.none) return;
    // A cap over the top and back of the head, a little bigger than the head.
    final cap = Vec3(r.x * 1.08, r.y * 1.06, r.z * 1.08);
    b.ellipsoid(c, cap, MeshPart.hair, upperOnly: true);
    if (hair == HairStyle.long) {
      b.tube([
        _Ring(shoulderY + 2, r.x * 1.1, r.z * 0.5),
        _Ring(c.y, r.x * 1.1, r.z * 0.9),
      ], 0, c.z - r.z * 0.55, MeshPart.hair, capBottom: true);
    } else if (hair == HairStyle.bun) {
      b.ellipsoid(Vec3(c.x, c.y + r.y * 0.75, c.z - r.z * 0.8), Vec3(r.x * 0.45, r.x * 0.45, r.x * 0.45),
          MeshPart.hair, stacks: 6, slices: 10);
    }
  }
}

/// One ring of the body: an ellipse at height [y].
class _Ring {
  final double y;
  final double a; // half width
  final double b; // half depth

  const _Ring(this.y, this.a, this.b);

  factory _Ring.girth(double y, double girth, double depthRatio) {
    final (a, b) = AvatarMesh.ellipseFor(girth, depthRatio);
    return _Ring(y, a, b);
  }
}

class _Builder {
  final List<Vec3> points = [];
  final List<int> triangles = [];
  final List<MeshPart> parts = [];

  void _tri(int a, int b, int c, MeshPart part) {
    triangles
      ..add(a)
      ..add(b)
      ..add(c);
    parts.add(part);
  }

  /// Joins rings, listed from the bottom up, into a tube centred at (cx, cz).
  void tube(List<_Ring> rings, double cx, double cz, MeshPart part,
      {bool capBottom = false, bool capTop = false}) {
    const n = AvatarMesh._segments;
    final start = points.length;
    for (final r in rings) {
      for (var i = 0; i < n; i++) {
        final t = 2 * math.pi * i / n;
        points.add(Vec3(cx + r.a * math.cos(t), r.y, cz + r.b * math.sin(t)));
      }
    }
    _joinRings(start, rings.length, n, part);
    if (capBottom) _cap(start, n, rings.first.y, cx, cz, part);
    if (capTop) _cap(start + (rings.length - 1) * n, n, rings.last.y, cx, cz, part);
  }

  /// Like [tube], but each ring moves out sideways as it goes down, so the
  /// arm hangs slightly away from the body.
  void armTube(List<_Ring> rings, double side, double topX, MeshPart part) {
    const n = AvatarMesh._segments;
    final start = points.length;
    final topY = rings.last.y;
    for (final r in rings) {
      final drop = (topY - r.y).clamp(0, 200).toDouble();
      final cx = side * (topX + drop * 0.07);
      for (var i = 0; i < n; i++) {
        final t = 2 * math.pi * i / n;
        points.add(Vec3(cx + r.a * math.cos(t), r.y, r.b * math.sin(t)));
      }
    }
    _joinRings(start, rings.length, n, part);
  }

  void _joinRings(int start, int count, int n, MeshPart part) {
    for (var k = 0; k < count - 1; k++) {
      final lo = start + k * n;
      final hi = lo + n;
      for (var i = 0; i < n; i++) {
        final j = (i + 1) % n;
        _tri(lo + i, lo + j, hi + i, part);
        _tri(lo + j, hi + j, hi + i, part);
      }
    }
  }

  void _cap(int ringStart, int n, double y, double cx, double cz, MeshPart part) {
    final centre = points.length;
    points.add(Vec3(cx, y, cz));
    for (var i = 0; i < n; i++) {
      _tri(centre, ringStart + i, ringStart + (i + 1) % n, part);
    }
  }

  /// An egg shape with radii [r] round [c]. [upperOnly] keeps the top and
  /// back, for a hair cap.
  void ellipsoid(Vec3 c, Vec3 r, MeshPart part, {int stacks = 10, int slices = 16, bool upperOnly = false}) {
    final start = points.length;
    for (var i = 0; i <= stacks; i++) {
      final phi = math.pi * i / stacks; // 0 at the top
      for (var j = 0; j < slices; j++) {
        final theta = 2 * math.pi * j / slices;
        points.add(Vec3(
          c.x + r.x * math.sin(phi) * math.cos(theta),
          c.y + r.y * math.cos(phi),
          c.z + r.z * math.sin(phi) * math.sin(theta),
        ));
      }
    }
    final lastStack = upperOnly ? stacks ~/ 2 : stacks;
    for (var i = 0; i < lastStack; i++) {
      for (var j = 0; j < slices; j++) {
        final a = start + i * slices + j;
        final b = start + i * slices + (j + 1) % slices;
        final c2 = a + slices;
        final d = b + slices;
        if (upperOnly) {
          // Keep the cap off the front of the face area: skip points facing the viewer low down.
          final p = points[c2];
          if (i >= stacks ~/ 3 && p.z > c.z + r.z * 0.35) continue;
        }
        _tri(a, b, c2, part);
        _tri(b, d, c2, part);
      }
    }
  }
}

/// Turns the avatar and flattens it onto the screen (US-070), and shades it
/// with one light from the front left.
class AvatarProjector {
  /// Turn round the vertical axis, in radians.
  final double yaw;
  final double width;
  final double height;
  final double heightCm;

  AvatarProjector({required this.yaw, required this.width, required this.height, required this.heightCm});

  late final double _cos = math.cos(yaw);
  late final double _sin = math.sin(yaw);
  late final double scale = (height * 0.92) / heightCm;

  /// The point turned by [yaw]. O(1).
  Vec3 turn(Vec3 p) => Vec3(p.x * _cos + p.z * _sin, p.y, -p.x * _sin + p.z * _cos);

  /// Screen position of an already turned point: (x, y).
  (double, double) screen(Vec3 t) => (width / 2 + t.x * scale, height * 0.96 - t.y * scale);

  static const Vec3 _light = Vec3(-0.35, 0.45, 0.82);

  /// Brightness from 0.35 to 1 for a turned triangle, by how much it faces the light.
  static double shade(Vec3 a, Vec3 b, Vec3 c) {
    var n = (b - a).cross(c - a);
    final len = n.length;
    if (len == 0) return 0.6;
    if (n.z < 0) n = Vec3(-n.x, -n.y, -n.z); // face the viewer
    final d = n.dot(_light) / len;
    return 0.35 + 0.65 * math.min(1.0, math.max(0.0, d));
  }
}
