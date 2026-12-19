import 'package:flutter_test/flutter_test.dart';
import 'package:naap/utils/avatar_mesh.dart';

void main() {
  const shape = AvatarShape(heightCm: 170, chest: 96, waist: 82, hip: 98, shoulder: 44, inseam: 78);

  test('an ellipse built for a girth measures that girth round', () {
    for (final ratio in [0.6, 0.72, 0.95]) {
      final (a, b) = AvatarMesh.ellipseFor(96, ratio);
      expect(AvatarMesh.perimeter(a, b), closeTo(96, 0.01));
      expect(b / a, closeTo(ratio, 0.0001));
    }
  });

  test('the body is small enough to turn smoothly', () {
    final mesh = AvatarMesh.build(shape);
    expect(mesh.triangleCount, lessThan(4000));
    expect(mesh.parts.length, mesh.triangleCount);
    for (final i in mesh.triangles) {
      expect(i, inInclusiveRange(0, mesh.points.length - 1));
    }
  });

  test('the measurement rings sit at the right girths', () {
    final mesh = AvatarMesh.build(shape);
    double around(List<Vec3> ring) {
      var total = 0.0;
      for (var i = 0; i < ring.length; i++) {
        total += (ring[(i + 1) % ring.length] - ring[i]).length;
      }
      return total;
    }

    expect(around(mesh.rings['chest']!), closeTo(96 * 1.04, 1.0));
    expect(around(mesh.rings['waist']!), closeTo(82 * 1.04, 1.0));
    expect(mesh.rings['chest']!.first.y, greaterThan(mesh.rings['waist']!.first.y));
    expect(mesh.rings['waist']!.first.y, greaterThan(mesh.rings['hip']!.first.y));
  });

  test('the body is as tall as the person', () {
    final mesh = AvatarMesh.build(shape, hair: HairStyle.none);
    final top = mesh.points.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    expect(top, closeTo(170, 3));
  });

  test('hair adds triangles and no hair adds none', () {
    final bald = AvatarMesh.build(shape, hair: HairStyle.none);
    final long = AvatarMesh.build(shape, hair: HairStyle.long);
    expect(long.triangleCount, greaterThan(bald.triangleCount));
    expect(bald.parts.contains(MeshPart.hair), isFalse);
  });
}
