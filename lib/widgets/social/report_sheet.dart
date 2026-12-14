import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../services/report_store.dart';

String reportReasonLabel(ReportReason r) {
  switch (r) {
    case ReportReason.fakeShop:
      return AppStrings.reasonFakeShop;
    case ReportReason.wrongItem:
      return AppStrings.reasonWrongItem;
    case ReportReason.offensive:
      return AppStrings.reasonOffensive;
    case ReportReason.other:
      return AppStrings.reasonOther;
  }
}

Future<ReportReason?> _pickReason(BuildContext context, String title) {
  return showModalBottomSheet<ReportReason>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          for (final r in ReportReason.values)
            ListTile(title: Text(reportReasonLabel(r)), onTap: () => Navigator.pop(context, r)),
        ],
      ),
    ),
  );
}

/// US-059 AC1 and AC2: pick a reason, the post is hidden from my feed and a
/// thank-you note shows. Returns true when a report was sent.
Future<bool> reportPost(BuildContext context, Post post) async {
  final reason = await _pickReason(context, AppStrings.reportPost);
  if (reason == null) return false;
  ReportStore.instance.reportPost(post, reason);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.reportThanks)));
  }
  return true;
}

/// US-059 AC4: the team gets the shop name and the reason.
Future<void> reportShop(BuildContext context, String shopId, String shopName) async {
  final reason = await _pickReason(context, AppStrings.reportShop);
  if (reason == null) return;
  ReportStore.instance.reportShop(shopId, shopName, reason);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.reportThanks)));
  }
}
