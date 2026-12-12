/// The seven values on My measurements (US-038), in the order they are shown.
///
/// [key] matches the field names in Measurements, so a screen can loop over
/// this list instead of naming each field. Height comes from the profile and
/// is edited on the Height screen, so it has no [editable] pencil here.
/// The ranges are realistic adult and child values in cm (US-040).
enum BodyMeasure {
  height('height', 50, 230, editable: false),
  chest('chest', 45, 160),
  waist('waist', 40, 160),
  hip('hip', 45, 170),
  shoulder('shoulder', 20, 65),
  sleeve('sleeve', 25, 80),
  inseam('inseam', 30, 100);

  final String key;
  final double minCm;
  final double maxCm;
  final bool editable;

  const BodyMeasure(this.key, this.minCm, this.maxCm, {this.editable = true});

  bool inRange(double cm) => cm >= minCm && cm <= maxCm;

  /// The six that come from a scan or a tape, without height.
  static List<BodyMeasure> get scanned => values.where((m) => m.editable).toList();

  static BodyMeasure fromKey(String key) => values.firstWhere((m) => m.key == key);
}
