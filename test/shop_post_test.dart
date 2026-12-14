import 'package:flutter_test/flutter_test.dart';
import 'package:naap/models/post.dart';
import 'package:naap/models/shop.dart';
import 'package:naap/utils/size_recommender.dart';

void main() {
  test('a shop survives a round trip through JSON', () {
    final shop = Shop(
      id: 'u1',
      name: 'Arnab Designs',
      pan: '123456789',
      phone: '9841234567',
      address: 'Patan',
      createdAt: DateTime(2026, 12, 14),
    );
    final back = Shop.fromJson('u1', shop.toJson());
    expect(back.name, 'Arnab Designs');
    expect(back.status, ShopStatus.pending);
    expect(back.isApproved, false);
    expect(back.verified, false);
    expect(back.createdAt, DateTime(2026, 12, 14));
  });

  test('an unknown status is read as pending', () {
    final shop = Shop.fromJson('u1', {'status': 'something'});
    expect(shop.status, ShopStatus.pending);
    expect(Shop.fromJson('u1', {'status': 'approved'}).isApproved, true);
  });

  test('a post survives a round trip through JSON', () {
    final post = Post(
      id: 'p1',
      shopId: 'u1',
      shopName: 'Arnab Designs',
      title: 'Cotton kurta',
      garment: Garment.dress,
      priceNpr: 2990,
      sizes: ['S', 'M'],
      caption: 'Hand block print',
      cover: 'AAEC', // three bytes: 0, 1, 2
      photoCount: 1,
      createdAt: DateTime(2026, 12, 14),
    );
    final back = Post.fromJson('p1', post.toJson());
    expect(back.title, 'Cotton kurta');
    expect(back.garment, Garment.dress);
    expect(back.sizes, ['S', 'M']);
    expect(back.priceNpr, 2990);
    expect(back.coverBytes, [0, 1, 2]);
  });
}
