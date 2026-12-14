import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../repo/report_repo.dart';

/// Why someone reports a post or shop (US-059 AC1).
enum ReportReason { fakeShop, wrongItem, offensive, other }

/// Reports (US-059), through ReportRepo. The posts I reported are kept in a
/// Set, so the feed skips them with an O(1) check per post.
class ReportStore {
  ReportStore._();
  static final ReportStore instance = ReportStore._();

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Set<String> _hidden = {};
  Future<void>? _loading;

  Future<void> load() => _loading ??= ReportRepo.instance.hiddenIds().then((ids) {
        _hidden
          ..clear()
          ..addAll(ids);
      });

  /// Hidden for me (I reported it) or for everyone (5 reports, AC3).
  bool isHidden(Post post) => _hidden.contains(post.id) || post.isHiddenByReports;

  void reportPost(Post post, ReportReason reason) {
    ReportRepo.instance.reportPost(postId: post.id, shopId: post.shopId, reason: reason.name);
    _hidden.add(post.id);
    revision.value++;
  }

  void reportShop(String shopId, String shopName, ReportReason reason) {
    ReportRepo.instance.reportShop(shopId: shopId, shopName: shopName, reason: reason.name);
  }

  void clear() {
    _hidden.clear();
    _loading = null;
  }
}
