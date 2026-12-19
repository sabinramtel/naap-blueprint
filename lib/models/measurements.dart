/// Body measurements in centimetres (US-017).
///
/// The camera scan arrives in a later sprint. Until then [Measurements.sample]
/// gives believable numbers worked out from height, marked as a sample so
/// Home can say so.
class Measurements {
  final double chest;
  final double waist;
  final double hip;
  final double shoulder;
  final double inseam;
  final double sleeve;
  final DateTime takenAt;
  final bool isSample;

  /// Names of the values the person corrected by hand (US-040), for example
  /// {'waist'}. The list shows "Edited" beside them.
  final Set<String> edited;

  /// True when the person typed all the values in themselves instead of
  /// scanning (US-068 AC2), so size advice can say so.
  final bool typed;

  /// The six keys in the order they are listed on screen.
  static const List<String> keys = ['chest', 'waist', 'hip', 'shoulder', 'inseam', 'sleeve'];

  const Measurements({
    required this.chest,
    required this.waist,
    required this.hip,
    required this.shoulder,
    required this.inseam,
    required this.sleeve,
    required this.takenAt,
    this.isSample = false,
    this.edited = const {},
    this.typed = false,
  });

  /// The value for one of [keys]. A switch over six names: O(1).
  double valueOf(String key) => switch (key) {
        'chest' => chest,
        'waist' => waist,
        'hip' => hip,
        'shoulder' => shoulder,
        'inseam' => inseam,
        'sleeve' => sleeve,
        _ => throw ArgumentError('Unknown measurement: $key'),
      };

  /// A copy with one value replaced by hand and marked as edited (US-040).
  /// The scan date stays the same, so the screen still shows when the scan was.
  Measurements copyWithValue(String key, double cm) {
    double pick(String k, double old) => k == key ? cm : old;
    valueOf(key); // throws for an unknown key before anything is built
    return Measurements(
      chest: pick('chest', chest),
      waist: pick('waist', waist),
      hip: pick('hip', hip),
      shoulder: pick('shoulder', shoulder),
      inseam: pick('inseam', inseam),
      sleeve: pick('sleeve', sleeve),
      takenAt: takenAt,
      isSample: isSample,
      edited: {...edited, key},
      typed: typed,
    );
  }

  /// Average body ratios to height. Six multiplications: O(1).
  factory Measurements.sample(int heightCm, {DateTime? now}) {
    double r(double ratio) => (heightCm * ratio * 2).roundToDouble() / 2; // nearest 0.5 cm
    return Measurements(
      chest: r(0.555),
      waist: r(0.475),
      hip: r(0.565),
      shoulder: r(0.255),
      inseam: r(0.45),
      sleeve: r(0.355),
      takenAt: now ?? DateTime.now(),
      isSample: true,
    );
  }

  Map<String, dynamic> toJson() => {
        'chest': chest,
        'waist': waist,
        'hip': hip,
        'shoulder': shoulder,
        'inseam': inseam,
        'sleeve': sleeve,
        'takenAt': takenAt.millisecondsSinceEpoch,
        'isSample': isSample,
        'edited': edited.toList(),
        'typed': typed,
      };

  factory Measurements.fromJson(Map<String, dynamic> json) => Measurements(
        chest: (json['chest'] as num).toDouble(),
        waist: (json['waist'] as num).toDouble(),
        hip: (json['hip'] as num).toDouble(),
        shoulder: (json['shoulder'] as num).toDouble(),
        inseam: (json['inseam'] as num).toDouble(),
        sleeve: (json['sleeve'] as num).toDouble(),
        takenAt: DateTime.fromMillisecondsSinceEpoch(json['takenAt'] as int),
        isSample: (json['isSample'] as bool?) ?? false,
        edited: {for (final k in (json['edited'] as List<dynamic>?) ?? const []) k as String},
        typed: (json['typed'] as bool?) ?? false,
      );
}
