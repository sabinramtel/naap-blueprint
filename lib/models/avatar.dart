import '../utils/avatar_mesh.dart';

/// My avatar's settings (US-069, US-071). The body itself is built on the
/// phone from the measurements, so only these few choices are saved, and no
/// photo is ever stored with them (US-071 AC4).
class Avatar {
  /// Six skin tones, from light to dark (US-071 AC2), as ARGB colours.
  static const List<int> skinTones = [
    0xFFF5D7C4,
    0xFFE8B896,
    0xFFD09A72,
    0xFFAE7651,
    0xFF8A5638,
    0xFF5E3A24,
  ];

  static const int hairColour = 0xFF2B1D14;

  final int skinTone; // index into [skinTones]
  final HairStyle hair;
  final bool showRings; // US-072 AC3
  final DateTime createdAt;

  const Avatar({this.skinTone = 2, this.hair = HairStyle.short, this.showRings = true, required this.createdAt});

  int get skinColour => skinTones[skinTone < 0 ? 0 : (skinTone >= skinTones.length ? skinTones.length - 1 : skinTone)];

  Avatar copyWith({int? skinTone, HairStyle? hair, bool? showRings}) => Avatar(
        skinTone: skinTone ?? this.skinTone,
        hair: hair ?? this.hair,
        showRings: showRings ?? this.showRings,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'skinTone': skinTone,
        'hair': hair.name,
        'showRings': showRings,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Avatar.fromJson(Map<String, dynamic> json) => Avatar(
        skinTone: (json['skinTone'] as num?)?.toInt() ?? 2,
        hair: _hair(json['hair']),
        showRings: json['showRings'] != false,
        createdAt: DateTime.fromMillisecondsSinceEpoch((json['createdAt'] as num?)?.toInt() ?? 0),
      );

  static HairStyle _hair(Object? name) {
    for (final h in HairStyle.values) {
      if (h.name == name) return h;
    }
    return HairStyle.short;
  }
}
