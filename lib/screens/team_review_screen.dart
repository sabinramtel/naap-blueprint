import 'dart:convert';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/shop.dart';
import '../services/admin_store.dart';
import 'post_screen.dart';

/// US-075: the NAAP team's review screen, only opened from Profile by
/// accounts on the admin list (AC1). Three lists:
///   pending shops, Approve or Reject (AC2)
///   badge requests with the registration photo, Grant or Refuse (AC3)
///   reported posts, Remove or Restore (AC4)
/// The database rules refuse these changes from anyone else.
class TeamReviewScreen extends StatelessWidget {
  const TeamReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.teamReview),
          bottom: TabBar(
            tabs: [
              Tab(text: AppStrings.reviewShops),
              Tab(text: AppStrings.reviewBadges),
              Tab(text: AppStrings.reviewReports),
            ],
          ),
        ),
        body: const TabBarView(children: [_ShopsTab(), _BadgesTab(), _ReportsTab()]),
      ),
    );
  }
}

/// Reloads a list whenever a decision is made, and shows an empty message
/// when there is nothing left to review.
class _ReviewList<T> extends StatefulWidget {
  final Future<List<T>> Function() load;
  final Widget Function(BuildContext context, T item) item;

  const _ReviewList({super.key, required this.load, required this.item});

  @override
  State<_ReviewList<T>> createState() => _ReviewListState<T>();
}

class _ReviewListState<T> extends State<_ReviewList<T>> {
  List<T>? items;

  @override
  void initState() {
    super.initState();
    AdminStore.instance.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    AdminStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final next = await widget.load();
    if (mounted) setState(() => items = next);
  }

  @override
  Widget build(BuildContext context) {
    final list = items;
    if (list == null) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return Center(child: Text(AppStrings.nothingToReview, style: TextStyle(color: AppColors.textSecondary)));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => widget.item(context, list[i]),
      ),
    );
  }
}

Widget _card({required Widget child}) => Card(
      elevation: 0,
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppColors.border)),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );

Widget _buttons({required String no, required VoidCallback onNo, required String yes, required VoidCallback onYes}) =>
    Row(
      children: [
        Expanded(child: OutlinedButton(onPressed: onNo, child: Text(no))),
        const SizedBox(width: 10),
        Expanded(child: FilledButton(onPressed: onYes, child: Text(yes))),
      ],
    );

class _ShopsTab extends StatelessWidget {
  const _ShopsTab();

  @override
  Widget build(BuildContext context) {
    return _ReviewList<Shop>(
      load: AdminStore.instance.pendingShops,
      item: (context, s) => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 4),
            Text('PAN ${s.pan} · ${s.phone}', style: TextStyle(color: AppColors.textSecondary)),
            Text(s.address, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            _buttons(
              no: AppStrings.reject,
              onNo: () => AdminStore.instance.decideShop(s.id, approve: false),
              yes: AppStrings.approve,
              onYes: () => AdminStore.instance.decideShop(s.id, approve: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgesTab extends StatelessWidget {
  const _BadgesTab();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return _ReviewList<BadgeRequest>(
      load: AdminStore.instance.badgeRequests,
      item: (context, r) => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.shop?.name ?? r.shopId,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.navy)),
            if (r.shop != null) Text('PAN ${r.shop!.pan}', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            if (r.document.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(base64Decode(r.document), fit: BoxFit.contain, cacheWidth: (width * dpr).round()),
              ),
            const SizedBox(height: 12),
            _buttons(
              no: AppStrings.refuse,
              onNo: () => AdminStore.instance.answerBadge(r.shopId, grant: false),
              yes: AppStrings.grant,
              onYes: () => AdminStore.instance.answerBadge(r.shopId, grant: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsTab extends StatelessWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context) {
    return _ReviewList<ReportGroup>(
      load: AdminStore.instance.reportGroups,
      item: (context, g) => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              g.post?.title ?? (g.postId == null ? AppStrings.reportedShop(g.shopName) : AppStrings.postGone),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.navy),
            ),
            Text(g.shopName, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text(AppStrings.reportCount(g.count), style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
            Text(
              [for (final e in g.reasons.entries) '${AppStrings.reasonName(e.key)} (${e.value})'].join(', '),
              style: TextStyle(color: AppColors.textSecondary),
            ),
            if (g.post != null)
              TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => PostScreen(postId: g.postId!))),
                child: Text(AppStrings.openPost),
              ),
            const SizedBox(height: 8),
            if (g.postId == null)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => AdminStore.instance.answerPost(g, remove: false),
                  child: Text(AppStrings.markChecked),
                ),
              )
            else
              _buttons(
                no: AppStrings.restore,
                onNo: () => AdminStore.instance.answerPost(g, remove: false),
                yes: AppStrings.remove,
                onYes: () => AdminStore.instance.answerPost(g, remove: true),
              ),
          ],
        ),
      ),
    );
  }
}
