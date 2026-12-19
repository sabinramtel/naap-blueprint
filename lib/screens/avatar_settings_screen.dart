import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/avatar.dart';
import '../services/avatar_store.dart';
import '../utils/avatar_mesh.dart';
import '../widgets/avatar/avatar_view.dart';

/// US-071: the avatar's look. Six skin tones (AC2) and hair styles (AC3),
/// shown on the avatar straight away. The avatar never has a face from my
/// photos (AC1) and no photo is stored with it (AC4): only these choices
/// are saved.
class AvatarSettingsScreen extends StatefulWidget {
  const AvatarSettingsScreen({super.key});

  @override
  State<AvatarSettingsScreen> createState() => _AvatarSettingsScreenState();
}

class _AvatarSettingsScreenState extends State<AvatarSettingsScreen> {
  Avatar? avatar;
  AvatarShape? shape;
  AvatarMesh? mesh;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final (a, s) = await (AvatarStore.instance.load(), AvatarStore.instance.shape()).wait;
    if (!mounted) return;
    setState(() {
      avatar = a;
      shape = s;
      if (a != null && s != null) mesh = AvatarMesh.build(s, hair: a.hair);
    });
  }

  void _change(Avatar next) {
    final s = shape;
    setState(() {
      if (s != null && next.hair != avatar?.hair) mesh = AvatarMesh.build(s, hair: next.hair);
      avatar = next;
    });
    AvatarStore.instance.save(next);
  }

  String _hairName(HairStyle h) => switch (h) {
        HairStyle.none => AppStrings.hairNone,
        HairStyle.short => AppStrings.hairShort,
        HairStyle.long => AppStrings.hairLong,
        HairStyle.bun => AppStrings.hairBun,
      };

  @override
  Widget build(BuildContext context) {
    final a = avatar;
    final m = mesh;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.avatarSettings)),
      body: a == null || m == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                SizedBox(
                  height: 300,
                  child: AvatarView(mesh: m, skinColour: a.skinColour, hairColour: Avatar.hairColour),
                ),
                const SizedBox(height: 12),
                Text(AppStrings.noFaceNote, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
                const SizedBox(height: 18),
                Text(AppStrings.skinTone, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < Avatar.skinTones.length; i++)
                      Semantics(
                        button: true,
                        selected: i == a.skinTone,
                        label: AppStrings.skinToneNumber(i + 1),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _change(a.copyWith(skinTone: i)),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Color(Avatar.skinTones[i]),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: i == a.skinTone ? AppColors.blue : AppColors.border,
                                width: i == a.skinTone ? 3 : 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(AppStrings.hairStyle, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final h in HairStyle.values)
                      ChoiceChip(
                        label: Text(_hairName(h)),
                        selected: h == a.hair,
                        onSelected: (_) => _change(a.copyWith(hair: h)),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
