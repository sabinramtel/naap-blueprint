import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../utils/avatar_mesh.dart';

/// US-070: the 3D avatar, turned by dragging left or right. It stays at the
/// angle where it is let go (AC2) and faces forward again on a double-tap
/// (AC3). Turn left and Turn right buttons sit under it for anyone using a
/// screen reader or who can't drag (AC4).
///
/// [overlay] draws on top of the body at the same angle, for the
/// measurement rings (US-072).
class AvatarView extends StatefulWidget {
  final AvatarMesh mesh;

  /// ARGB colours for the skin and the hair.
  final int skinColour;
  final int hairColour;
  final Widget Function(double yaw)? overlay;

  const AvatarView({
    super.key,
    required this.mesh,
    required this.skinColour,
    required this.hairColour,
    this.overlay,
  });

  @override
  State<AvatarView> createState() => _AvatarViewState();
}

class _AvatarViewState extends State<AvatarView> with SingleTickerProviderStateMixin {
  /// The current turn in radians; 0 faces forward.
  double yaw = 0;
  double _from = 0;
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 350))
    ..addListener(() => setState(() => yaw = _from * (1 - Curves.easeOut.transform(_back.value))));

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    _back.stop();
    setState(() => yaw += d.delta.dx * 0.012);
  }

  /// AC3: turns back the short way round to face forward.
  void _faceForward() {
    final full = 2 * math.pi;
    var y = yaw % full;
    if (y > math.pi) y -= full;
    _from = y;
    _back.forward(from: 0);
  }

  void _turn(double by) {
    _back.stop();
    setState(() => yaw += by);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onHorizontalDragUpdate: _drag,
            onDoubleTap: _faceForward,
            child: Semantics(
              label: AppStrings.avatarSemantics,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _AvatarPainter(
                        mesh: widget.mesh,
                        yaw: yaw,
                        skin: widget.skinColour,
                        hair: widget.hairColour,
                      ),
                    ),
                  ),
                  if (widget.overlay != null) widget.overlay!(yaw),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: AppStrings.turnLeft,
              onPressed: () => _turn(-math.pi / 6),
              icon: Icon(Icons.rotate_left, color: AppColors.blue),
            ),
            TextButton(onPressed: _faceForward, child: Text(AppStrings.faceForward)),
            IconButton(
              tooltip: AppStrings.turnRight,
              onPressed: () => _turn(math.pi / 6),
              icon: Icon(Icons.rotate_right, color: AppColors.blue),
            ),
          ],
        ),
      ],
    );
  }
}

/// Draws the body as flat-shaded triangles, the farthest first so nearer
/// ones cover them (the painter's algorithm). Per frame: O(t log t) for the
/// sort of t triangles, about 1,700, well inside 30 frames per second on a
/// 4 GB phone (US-073 AC2).
class _AvatarPainter extends CustomPainter {
  final AvatarMesh mesh;
  final double yaw;
  final int skin;
  final int hair;

  _AvatarPainter({required this.mesh, required this.yaw, required this.skin, required this.hair});

  static Color _shaded(int argb, double light) {
    int c(int shift) => (((argb >> shift) & 0xFF) * light).round().clamp(0, 255).toInt();
    return Color.fromARGB(255, c(16), c(8), c(0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final proj = AvatarProjector(yaw: yaw, width: size.width, height: size.height, heightCm: mesh.heightCm);
    final turned = [for (final p in mesh.points) proj.turn(p)];
    final count = mesh.triangleCount;
    final depth = Float64List(count);
    final tri = mesh.triangles;
    for (var t = 0; t < count; t++) {
      depth[t] = turned[tri[3 * t]].z + turned[tri[3 * t + 1]].z + turned[tri[3 * t + 2]].z;
    }
    final order = List<int>.generate(count, (i) => i)..sort((a, b) => depth[a].compareTo(depth[b]));

    final positions = <Offset>[];
    final colours = <Color>[];
    for (final t in order) {
      final a = turned[tri[3 * t]];
      final b = turned[tri[3 * t + 1]];
      final c = turned[tri[3 * t + 2]];
      final colour = _shaded(mesh.parts[t] == MeshPart.hair ? hair : skin, AvatarProjector.shade(a, b, c));
      for (final p in [a, b, c]) {
        final (x, y) = proj.screen(p);
        positions.add(Offset(x, y));
        colours.add(colour);
      }
    }
    canvas.drawVertices(ui.Vertices(ui.VertexMode.triangles, positions, colors: colours), BlendMode.dst, Paint());
  }

  @override
  bool shouldRepaint(_AvatarPainter old) =>
      old.yaw != yaw || old.mesh != mesh || old.skin != skin || old.hair != hair;
}
