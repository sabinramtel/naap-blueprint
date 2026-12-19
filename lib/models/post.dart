import 'dart:convert';
import 'dart:typed_data';

import '../utils/size_recommender.dart';

/// A product post from a shop (US-047). Shoppers see it in the feed (US-052).
///
/// Photos: the first photo (the cover) is kept on the post itself, so a page
/// of the feed is one query with no extra reads. The other photos sit in
/// posts/{id}/photos and are only loaded when someone opens the post.
///
/// Likes, comments and reports are counters on the post, so showing them
/// never means counting documents.
class Post {
  static const int maxPhotos = 4;

  /// US-059: a post with this many reports is hidden until the team checks it.
  static const int hideAfterReports = 5;

  final String id;
  final String shopId;
  final String shopName;
  final String title;
  final Garment garment;
  final int priceNpr;
  final List<String> sizes;
  final String caption;
  final String fabric; // US-058
  final String care; // US-058
  final Map<String, int> stock; // US-050: pieces left per size; empty means not tracked
  final Map<String, double> garmentCm; // US-049: chest, length and sleeve from the garment scan
  final String? cover; // the first photo as base64 JPEG
  final int photoCount;
  final int likes;
  final int comments;
  final int reports;

  /// US-075: taken down by the NAAP team after reports. Only the team sets
  /// it, so it is read here but never written by toJson.
  final bool removed;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.title,
    required this.garment,
    required this.priceNpr,
    required this.sizes,
    this.caption = '',
    this.fabric = '',
    this.care = '',
    this.stock = const {},
    this.garmentCm = const {},
    this.cover,
    this.photoCount = 0,
    this.likes = 0,
    this.comments = 0,
    this.reports = 0,
    this.removed = false,
    required this.createdAt,
  });

  /// The cover decoded once and then reused, so scrolling the feed never
  /// decodes the same photo twice. O(photo size) the first time, O(1) after.
  late final Uint8List? coverBytes = cover == null ? null : base64Decode(cover!);

  /// US-050 AC2: a size with stock tracked and 0 left. Map lookup: O(1).
  bool isSoldOut(String size) => stock.isNotEmpty && (stock[size] ?? 0) <= 0;

  /// Every listed size is sold out.
  bool get isAllSoldOut => sizes.isNotEmpty && sizes.every(isSoldOut);

  /// US-059 AC3, and US-075: removed by the team.
  bool get isHiddenByReports => removed || reports >= hideAfterReports;

  Map<String, dynamic> toJson() => {
        'shopId': shopId,
        'shopName': shopName,
        'title': title,
        'garment': garment.name,
        'priceNpr': priceNpr,
        'sizes': sizes,
        'caption': caption,
        'fabric': fabric,
        'care': care,
        'stock': stock,
        'garmentCm': garmentCm,
        'cover': cover,
        'photoCount': photoCount,
        'likes': likes,
        'comments': comments,
        'reports': reports,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Post.fromJson(String id, Map<String, dynamic> json) => Post(
        id: id,
        shopId: json['shopId'] as String? ?? '',
        shopName: json['shopName'] as String? ?? '',
        title: json['title'] as String? ?? '',
        garment: _garment(json['garment']),
        priceNpr: (json['priceNpr'] as num?)?.toInt() ?? 0,
        sizes: [for (final s in (json['sizes'] as List?) ?? const []) s.toString()],
        caption: json['caption'] as String? ?? '',
        fabric: json['fabric'] as String? ?? '',
        care: json['care'] as String? ?? '',
        stock: {
          for (final e in ((json['stock'] as Map?) ?? const {}).entries) e.key.toString(): (e.value as num).toInt(),
        },
        garmentCm: {
          for (final e in ((json['garmentCm'] as Map?) ?? const {}).entries)
            e.key.toString(): (e.value as num).toDouble(),
        },
        cover: json['cover'] as String?,
        photoCount: (json['photoCount'] as num?)?.toInt() ?? 0,
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        comments: (json['comments'] as num?)?.toInt() ?? 0,
        reports: (json['reports'] as num?)?.toInt() ?? 0,
        removed: json['removed'] == true,
        createdAt: DateTime.fromMillisecondsSinceEpoch((json['createdAt'] as num?)?.toInt() ?? 0),
      );

  /// A copy with new counters, used after a like or comment so the screen
  /// updates at once without reading the post again.
  Post withCounts({int? likes, int? comments}) => Post(
        id: id,
        shopId: shopId,
        shopName: shopName,
        title: title,
        garment: garment,
        priceNpr: priceNpr,
        sizes: sizes,
        caption: caption,
        fabric: fabric,
        care: care,
        stock: stock,
        garmentCm: garmentCm,
        cover: cover,
        photoCount: photoCount,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        reports: reports,
        removed: removed,
        createdAt: createdAt,
      );

  static Garment _garment(Object? name) {
    for (final g in Garment.values) {
      if (g.name == name) return g;
    }
    return Garment.top;
  }
}
