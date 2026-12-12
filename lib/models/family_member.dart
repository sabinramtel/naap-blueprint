/// Who a family profile is to the account holder (US-043).
enum Relation {
  spouse('spouse'),
  child('child'),
  parent('parent'),
  sibling('sibling'),
  other('other');

  final String code;
  const Relation(this.code);

  static Relation fromCode(String? code) =>
      Relation.values.firstWhere((r) => r.code == code, orElse: () => Relation.other);
}

/// A family member whose measurements are kept under the same account (US-043).
///
/// [heightCm] sets the scale when they are scanned, the same way the account
/// holder's own height does.
class FamilyMember {
  final String id;
  final String name;
  final Relation relation;
  final int heightCm;

  static const int minHeightCm = 50;
  static const int maxHeightCm = 230;

  const FamilyMember({required this.id, required this.name, required this.relation, required this.heightCm});

  static bool isHeightValid(int cm) => cm >= minHeightCm && cm <= maxHeightCm;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'relation': relation.code, 'heightCm': heightCm};

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
        id: json['id'] as String,
        name: json['name'] as String,
        relation: Relation.fromCode(json['relation'] as String?),
        heightCm: (json['heightCm'] as num?)?.toInt() ?? 165,
      );
}
