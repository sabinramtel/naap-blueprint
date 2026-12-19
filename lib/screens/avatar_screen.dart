import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/avatar.dart';
import '../services/avatar_store.dart';
import '../services/measurement_store.dart';
import '../services/unit_store.dart';
import '../utils/avatar_mesh.dart';
import '../utils/length_units.dart';
import '../widgets/avatar/avatar_view.dart';
import '../widgets/avatar/delete_avatar_sheet.dart';
import '../widgets/avatar/measure_rings.dart';
import 'avatar_settings_screen.dart';
import 'body_scan_intro_screen.dart';

/// US-069: My avatar, a 3D body built from my saved measurements (AC1) that
/// follows them when they change (AC2), with a loading animation while it is
/// built (AC3) and a "Demo avatar" label (AC4).
///
/// Also here: turning it (US-070), the look (US-071), the measurement rings
/// (US-072) and deleting it (US-074).
class AvatarScreen extends StatefulWidget {
  const AvatarScreen({super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  bool loading = true;
  bool building = false;
  Avatar? avatar;
  AvatarShape? shape;
  AvatarMesh? mesh;

  @override
  void initState() {
    super.initState();
    MeasurementStore.instance.revision.addListener(_load);
    AvatarStore.instance.revision.addListener(_load);
    UnitStore.instance.load();
    _load();
  }

  @override
  void dispose() {
    MeasurementStore.instance.revision.removeListener(_load);
    AvatarStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  /// Reads the avatar settings and body sizes, then builds the body. The
  /// build takes a few milliseconds; the short pause lets the loading
  /// animation show instead of a flash.
  Future<void> _load() async {
    final (a, s) = await (AvatarStore.instance.load(), AvatarStore.instance.shape()).wait;
    if (!mounted) return;
    setState(() {
      avatar = a;
      shape = s;
      loading = false;
      building = a != null && s != null;
    });
    if (a == null || s == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final built = AvatarMesh.build(s, hair: a.hair);
    if (!mounted) return;
    setState(() {
      mesh = built;
      building = false;
    });
  }

  Future<void> _create() async {
    setState(() => building = true);
    await AvatarStore.instance.create();
  }

  Future<void> _delete() async {
    final deleted = await showDeleteAvatarSheet(context);
    if (!deleted || !mounted) return;
    setState(() => mesh = null);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.avatarDeleted)));
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  Widget _message(IconData icon, String text, {required String action, required VoidCallback onPressed}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 80, color: AppColors.blue),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppColors.textSecondary, height: 1.4)),
            const SizedBox(height: 20),
            FilledButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }

  Widget _building() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(AppStrings.buildingAvatar, style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );

  Widget _avatar(Avatar a, AvatarShape s, AvatarMesh m) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(
            children: [
              // AC4: the avatar is a prototype.
              Chip(
                avatar: Icon(Icons.science_outlined, size: 18, color: AppColors.blue),
                label: Text(AppStrings.demoAvatar),
              ),
              const Spacer(),
              Text(AppStrings.showMeasurements, style: TextStyle(color: AppColors.navy)),
              // US-072 AC3.
              Switch(
                value: a.showRings,
                onChanged: (on) => AvatarStore.instance.save(a.copyWith(showRings: on)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<LengthUnit>(
            valueListenable: UnitStore.instance.unit,
            builder: (context, unit, _) => AvatarView(
              mesh: m,
              skinColour: a.skinColour,
              hairColour: Avatar.hairColour,
              overlay: a.showRings
                  ? (yaw) => MeasureRings(
                        mesh: m,
                        yaw: yaw,
                        unit: unit,
                        values: {'chest': s.chest, 'waist': s.waist, 'hip': s.hip},
                      )
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(AppStrings.dragToTurn, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = avatar;
    final s = shape;
    final m = mesh;
    Widget body;
    if (loading) {
      body = _building();
    } else if (s == null) {
      body = _message(Icons.accessibility_new, AppStrings.avatarNeedsMeasurements,
          action: AppStrings.scanMyBody, onPressed: () => _open(const BodyScanIntroScreen()));
    } else if (a == null) {
      body = building
          ? _building()
          : _message(Icons.face_retouching_natural, AppStrings.createAvatarHelp,
              action: AppStrings.createAvatar, onPressed: _create);
    } else if (building || m == null) {
      body = _building();
    } else {
      body = _avatar(a, s, m);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.myAvatar),
        actions: [
          if (a != null)
            PopupMenuButton<int>(
              tooltip: AppStrings.more,
              onSelected: (v) {
                if (v == 0) {
                  _open(const AvatarSettingsScreen());
                } else {
                  _delete();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 0, child: Text(AppStrings.avatarSettings)),
                PopupMenuItem(value: 1, child: Text(AppStrings.deleteAvatar)),
              ],
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}
