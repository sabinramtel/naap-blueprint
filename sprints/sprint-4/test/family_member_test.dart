import 'package:flutter_test/flutter_test.dart';
import 'package:naap/models/family_member.dart';

void main() {
  test('a family member survives saving and loading', () {
    const m = FamilyMember(id: '1', name: 'Sita', relation: Relation.spouse, heightCm: 158);
    final back = FamilyMember.fromJson(m.toJson());
    expect(back.id, '1');
    expect(back.name, 'Sita');
    expect(back.relation, Relation.spouse);
    expect(back.heightCm, 158);
  });

  test('an unknown relation reads as other', () {
    expect(Relation.fromCode('cousin'), Relation.other);
    expect(Relation.fromCode(null), Relation.other);
  });

  test('children can be shorter than the adult height limit', () {
    expect(FamilyMember.isHeightValid(90), isTrue);
    expect(FamilyMember.isHeightValid(40), isFalse);
    expect(FamilyMember.isHeightValid(231), isFalse);
  });
}
