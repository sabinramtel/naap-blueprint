import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../models/shop.dart';
import '../../services/post_store.dart';
import '../../services/shop_store.dart';
import '../../widgets/primary_button.dart';
import 'new_post_screen.dart';
import 'shop_profile_screen.dart';
import 'shop_signup_screen.dart';
import 'size_chart_upload_screen.dart';
import 'stock_screen.dart';

/// US-046: the Business workspace. Pending shops see "Waiting for approval"
/// (AC4); approved shops can post their clothes (US-047), open their shop
/// page (US-048), carry on with drafts, see sizes running low (US-050 AC3)
/// and upload their size chart (US-065).
class ShopWorkspaceScreen extends StatefulWidget {
  const ShopWorkspaceScreen({super.key});

  @override
  State<ShopWorkspaceScreen> createState() => _ShopWorkspaceScreenState();
}

class _ShopWorkspaceScreenState extends State<ShopWorkspaceScreen> {
  Shop? shop;
  bool loading = true;
  bool checking = false;
  List<Post> drafts = [];
  // (post, size, pieces left) for every size under StockScreen.lowStock.
  List<(Post, String, int)> lowStock = [];

  @override
  void initState() {
    super.initState();
    PostStore.instance.revision.addListener(_loadPosts);
    _load();
  }

  @override
  void dispose() {
    PostStore.instance.revision.removeListener(_loadPosts);
    super.dispose();
  }

  Future<void> _load() async {
    final s = await ShopStore.instance.mine();
    if (!mounted) return;
    setState(() {
      shop = s;
      loading = false;
    });
    if (s != null && s.isApproved) _loadPosts();
  }

  /// Drafts, and one pass over my posts (up to 5 pages of 12) to find sizes
  /// running low: O(posts x sizes).
  Future<void> _loadPosts() async {
    final s = shop;
    if (s == null || !s.isApproved) return;
    final d = await PostStore.instance.drafts();
    final low = <(Post, String, int)>[];
    Object? after;
    for (var page = 0; page < 5; page++) {
      final (posts, next) = await PostStore.instance.shopPage(s.id, after: after);
      for (final p in posts) {
        for (final e in p.stock.entries) {
          if (e.value < StockScreen.lowStock) low.add((p, e.key, e.value));
        }
      }
      if (next == null) break;
      after = next;
    }
    if (!mounted) return;
    setState(() {
      drafts = d;
      lowStock = low;
    });
  }

  /// Asks the server, because the team approves shops from the console.
  Future<void> _checkAgain() async {
    setState(() => checking = true);
    final s = await ShopStore.instance.mine(fresh: true);
    if (!mounted) return;
    setState(() {
      shop = s;
      checking = false;
    });
    if (s != null && s.status == ShopStatus.pending) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.stillPending)));
    }
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  Widget _message(IconData icon, String title, String body, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, size: 56, color: AppColors.blue),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
          if (action != null) ...[const SizedBox(height: 24), action],
        ],
      ),
    );
  }

  Widget _approved(Shop s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.blueSoft,
              child: Icon(Icons.storefront, color: AppColors.blue),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  Text(s.address, style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // US-050 AC3: the low stock alert.
        if (lowStock.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.tape.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.lowStockTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                for (final (p, size, left) in lowStock)
                  InkWell(
                    onTap: () => _open(StockScreen(post: p)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(AppStrings.lowStockLine(p.title, size, left)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        PrimaryButton(label: AppStrings.newPost, onPressed: () => _open(NewPostScreen(shop: s))),
        const SizedBox(height: 10),
        PrimaryButton(
          label: AppStrings.myShopPage,
          outlined: true,
          onPressed: () => _open(ShopProfileScreen(shopId: s.id)),
        ),
        const SizedBox(height: 10),
        // US-065: the shop's own size chart, used for size advice on its products.
        PrimaryButton(
          label: AppStrings.uploadSizeChart,
          outlined: true,
          onPressed: () => _open(const SizeChartUploadScreen()),
        ),
        if (drafts.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(AppStrings.drafts, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 6),
          for (final d in drafts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_note),
              title: Text(d.title.isEmpty ? AppStrings.untitled : d.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(NewPostScreen(shop: s, existing: d, draft: true)),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = shop;
    Widget body;
    if (loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (s == null) {
      body = _message(Icons.storefront_outlined, AppStrings.businessAccount, AppStrings.businessHelp,
          action: PrimaryButton(
            label: AppStrings.sellOnNaap,
            onPressed: () => Navigator.of(context)
                .pushReplacement(MaterialPageRoute(builder: (_) => const ShopSignupScreen())),
          ));
    } else {
      switch (s.status) {
        case ShopStatus.pending:
          body = _message(Icons.hourglass_top, AppStrings.waitingForApproval, AppStrings.waitingHelp,
              action: PrimaryButton(label: AppStrings.checkAgain, loading: checking, onPressed: _checkAgain));
        case ShopStatus.rejected:
          body = _message(Icons.info_outline, AppStrings.shopRejected, AppStrings.shopRejectedHelp);
        case ShopStatus.approved:
          body = _approved(s);
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(s?.isApproved == true ? AppStrings.myShop : AppStrings.businessAccount)),
      body: SafeArea(child: body),
    );
  }
}
