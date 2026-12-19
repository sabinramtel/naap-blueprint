import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../models/shop.dart';
import '../repo/admin_repo.dart';
import 'post_store.dart';
import 'shop_store.dart';

/// A shop asking for the verified badge (US-051, US-075).
class BadgeRequest {
  final String shopId;
  final String document; // base64 photo of the PAN or VAT registration
  final Shop? shop;

  const BadgeRequest({required this.shopId, required this.document, required this.shop});
}

/// All reports about one post, or about one shop when [post] is null.
class ReportGroup {
  final String? postId;
  final String shopId;
  final String shopName;
  final Post? post;
  final List<String> reportIds;
  final Map<String, int> reasons; // reason -> how many times

  const ReportGroup({
    required this.postId,
    required this.shopId,
    required this.shopName,
    required this.post,
    required this.reportIds,
    required this.reasons,
  });

  int get count => reportIds.length;
}

/// The Team review screen's data (US-075), through AdminRepo.
class AdminStore {
  AdminStore._();
  static final AdminStore instance = AdminStore._();

  /// Goes up after every decision, so the lists refresh.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  bool? _isAdmin;

  /// Asked once per session; Profile shows Team review only when true (AC1).
  Future<bool> isAdmin() async => _isAdmin ??= await AdminRepo.instance.isAdmin();

  Future<List<Shop>> pendingShops() async => [
        for (final d in await AdminRepo.instance.pendingShops()) Shop.fromJson(d.id, d.data()),
      ];

  void decideShop(String shopId, {required bool approve}) {
    AdminRepo.instance.setShopStatus(shopId, approve ? 'approved' : 'rejected');
    revision.value++;
  }

  Future<List<BadgeRequest>> badgeRequests() async {
    final docs = await AdminRepo.instance.badgeRequests();
    return [
      for (final d in docs)
        BadgeRequest(
          shopId: d.id,
          document: d.data()['document'] as String? ?? '',
          shop: await ShopStore.instance.byId(d.id, fresh: true),
        ),
    ];
  }

  void answerBadge(String shopId, {required bool grant}) {
    AdminRepo.instance.answerBadge(shopId, grant: grant);
    revision.value++;
  }

  /// Reports grouped by post, most reported first. One pass to group with a
  /// Map: O(reports), then a sort of the groups: O(g log g).
  Future<List<ReportGroup>> reportGroups() async {
    final docs = await AdminRepo.instance.reports();
    final byKey = <String, List<Map<String, dynamic>>>{};
    final ids = <String, List<String>>{};
    for (final d in docs) {
      final data = d.data();
      final postId = data['postId'] as String?;
      final key = postId ?? 'shop:${data['shopId']}';
      (byKey[key] ??= []).add(data);
      (ids[key] ??= []).add(d.id);
    }
    final groups = <ReportGroup>[];
    for (final e in byKey.entries) {
      final first = e.value.first;
      final postId = first['postId'] as String?;
      final reasons = <String, int>{};
      for (final r in e.value) {
        final reason = r['reason'] as String? ?? 'other';
        reasons[reason] = (reasons[reason] ?? 0) + 1;
      }
      final post = postId == null ? null : await PostStore.instance.byId(postId, fresh: true);
      groups.add(ReportGroup(
        postId: postId,
        shopId: first['shopId'] as String? ?? '',
        shopName: post?.shopName ?? (first['shopName'] as String? ?? ''),
        post: post,
        reportIds: ids[e.key]!,
        reasons: reasons,
      ));
    }
    groups.sort((a, b) => b.count.compareTo(a.count));
    return groups;
  }

  void answerPost(ReportGroup group, {required bool remove}) {
    final id = group.postId;
    if (id == null) {
      AdminRepo.instance.clearReports(group.reportIds);
    } else {
      AdminRepo.instance.answerPost(id, group.reportIds, remove: remove);
    }
    revision.value++;
  }

  void clear() => _isAdmin = null;
}
