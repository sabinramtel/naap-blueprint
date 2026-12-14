import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../models/shop.dart';
import '../../services/auth_service.dart';
import '../../services/post_store.dart';
import '../../services/shop_store.dart';
import '../../widgets/social/follow_button.dart';
import '../../widgets/social/report_sheet.dart';
import '../../widgets/social/verified_badge.dart';
import '../post_screen.dart';
import 'badge_request_screen.dart';
import 'new_post_screen.dart';
import 'stock_screen.dart';

/// US-048: a shop's profile: logo, name, location, bio and followers (AC1),
/// then its posts in a grid, newest first (AC2), 12 at a time (AC3).
/// The owner sees Edit profile instead of Follow (AC4), and can edit a post
/// or its stock by pressing and holding it.
class ShopProfileScreen extends StatefulWidget {
  final String shopId;

  const ShopProfileScreen({super.key, required this.shopId});

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  final scroll = ScrollController();
  Shop? shop;
  final List<Post> posts = [];
  Object? cursor;
  bool done = false;
  bool loading = false;

  bool get isOwner => widget.shopId == AuthService.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    scroll.addListener(_onScroll);
    ShopStore.instance.revision.addListener(_shopChanged);
    PostStore.instance.revision.addListener(_postsChanged);
    _shopChanged();
    _more();
  }

  @override
  void dispose() {
    scroll.dispose();
    ShopStore.instance.revision.removeListener(_shopChanged);
    PostStore.instance.revision.removeListener(_postsChanged);
    super.dispose();
  }

  Future<void> _shopChanged() async {
    final s = await ShopStore.instance.byId(widget.shopId);
    if (mounted) setState(() => shop = s);
  }

  /// A post was published or its stock changed: start the grid again.
  void _postsChanged() {
    setState(() {
      posts.clear();
      cursor = null;
      done = false;
    });
    _more(fresh: true);
  }

  void _onScroll() {
    if (loading || done || !scroll.hasClients) return;
    if (scroll.position.pixels > scroll.position.maxScrollExtent - 400) _more();
  }

  Future<void> _more({bool fresh = false}) async {
    if (loading || done) return;
    setState(() => loading = true);
    final (page, next) = await PostStore.instance.shopPage(widget.shopId, after: cursor, fresh: fresh);
    if (!mounted) return;
    setState(() {
      posts.addAll(page);
      cursor = next;
      done = next == null;
      loading = false;
    });
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  Future<void> _ownerActions(Post p) async {
    final s = shop;
    if (!isOwner || s == null) return;
    final choice = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.edit_outlined), title: Text(AppStrings.editPost), onTap: () => Navigator.pop(context, 0)),
            ListTile(leading: const Icon(Icons.inventory_2_outlined), title: Text(AppStrings.stock), onTap: () => Navigator.pop(context, 1)),
          ],
        ),
      ),
    );
    if (choice == 0) _open(NewPostScreen(shop: s, existing: p));
    if (choice == 1) _open(StockScreen(post: p));
  }

  Future<void> _editShop(Shop s) async {
    final name = TextEditingController(text: s.name);
    final bio = TextEditingController(text: s.bio);
    final address = TextEditingController(text: s.address);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.editShop, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(controller: name, decoration: InputDecoration(labelText: AppStrings.storeName)),
            TextField(controller: address, decoration: InputDecoration(labelText: AppStrings.shopAddress)),
            TextField(
              controller: bio,
              maxLines: 3,
              maxLength: 200,
              decoration: InputDecoration(labelText: AppStrings.shopBio),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.save)),
          ],
        ),
      ),
    );
    if (saved == true && name.text.trim().length >= 2) {
      await ShopStore.instance.updateMine(name: name.text, bio: bio.text, address: address.text);
    }
    name.dispose();
    bio.dispose();
    address.dispose();
  }

  Widget _header(Shop s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.blueSoft,
                child: Icon(Icons.storefront, size: 32, color: AppColors.blue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(s.name,
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.navy)),
                      ),
                      VerifiedBadge(shopId: s.id, size: 18),
                    ]),
                    Text(s.address, style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(AppStrings.followerCount(s.followers), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          if (s.bio.isNotEmpty) ...[const SizedBox(height: 12), Text(s.bio, style: const TextStyle(height: 1.4))],
          const SizedBox(height: 14),
          if (isOwner)
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton(onPressed: () => _editShop(s), child: Text(AppStrings.editProfile)),
                FilledButton(onPressed: () => _open(NewPostScreen(shop: s)), child: Text(AppStrings.newPost)),
                if (!s.verified)
                  TextButton(onPressed: () => _open(const BadgeRequestScreen()), child: Text(AppStrings.getVerified)),
              ],
            )
          else
            SizedBox(width: double.infinity, child: FollowButton(shopId: s.id, shopName: s.name)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = shop;
    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final tile = (width / 3 * dpr).round();
    return Scaffold(
      appBar: AppBar(
        title: Text(s?.name ?? ''),
        actions: [
          if (!isOwner && s != null)
            PopupMenuButton<int>(
              tooltip: AppStrings.more,
              onSelected: (_) => reportShop(context, s.id, s.name),
              itemBuilder: (_) => [PopupMenuItem(value: 0, child: Text(AppStrings.reportShop))],
            ),
        ],
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              controller: scroll,
              slivers: [
                SliverToBoxAdapter(child: _header(s)),
                // Built lazily: only the tiles on screen exist.
                SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                    childAspectRatio: 4 / 5,
                  ),
                  itemCount: posts.length,
                  itemBuilder: (context, i) {
                    final p = posts[i];
                    final bytes = p.coverBytes;
                    return GestureDetector(
                      onTap: () => _open(PostScreen(postId: p.id)),
                      onLongPress: () => _ownerActions(p),
                      child: bytes == null
                          ? Container(color: AppColors.blueSoft, child: Icon(Icons.checkroom, color: AppColors.blue))
                          : Image.memory(bytes, fit: BoxFit.cover, cacheWidth: tile),
                    );
                  },
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: loading
                        ? const Center(child: CircularProgressIndicator())
                        : posts.isEmpty
                            ? Text(AppStrings.noPostsYet,
                                textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary))
                            : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
    );
  }
}
