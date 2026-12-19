import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/post.dart';
import '../services/avatar_store.dart';
import '../services/post_store.dart';
import '../services/size_chart_store.dart';
import '../utils/share_post.dart';
import '../widgets/size/size_advice_card.dart';
import '../widgets/size/size_chart_table.dart';
import '../widgets/social/comments_sheet.dart';
import '../widgets/social/like_button.dart';
import '../widgets/social/save_button.dart';
import '../widgets/social/verified_badge.dart';
import 'avatar_screen.dart';
import 'shop/shop_profile_screen.dart';

/// US-058: the product page for a shop's post. Photos you can swipe (AC2),
/// shop, name, price, sizes, fabric and care (AC1), the size chart (AC3), and
/// Try on and Add to bag kept at the bottom while you scroll (AC4).
/// Sprint 6: my size and how it fits near the top (US-062, US-064, US-067,
/// US-068), and the shop's size chart (US-066).
///
/// The post shows at once from memory, then is read fresh from the server so
/// sold-out sizes are never stale (US-050 AC4). The other photos load only
/// here, never in the feed.
class PostScreen extends StatefulWidget {
  final String postId;

  const PostScreen({super.key, required this.postId});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  Post? post;
  List<Uint8List> photos = [];
  bool missing = false;
  int page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cached = await PostStore.instance.byId(widget.postId);
    if (!mounted) return;
    setState(() {
      post = cached;
      if (cached?.coverBytes != null) photos = [cached!.coverBytes!];
    });
    final fresh = await PostStore.instance.byId(widget.postId, fresh: true);
    if (!mounted) return;
    setState(() {
      post = fresh ?? cached;
      missing = post == null;
    });
    if (post == null || post!.photoCount <= 1) return;
    final all = await PostStore.instance.photosOf(widget.postId);
    if (!mounted || all.isEmpty) return;
    // Decoded once here, not on every swipe.
    setState(() => photos = [for (final p in all) base64Decode(p)]);
  }

  void _comingSoon() =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.comingInLaterSprint)));

  /// US-074 AC3: try-on needs an avatar, so ask for one if it was deleted
  /// or never made. Try-on itself arrives in Sprint 7.
  Future<void> _tryOn() async {
    final avatar = await AvatarStore.instance.load();
    if (!mounted) return;
    if (avatar != null) {
      _comingSoon();
      return;
    }
    final create = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.needAvatarTitle),
        content: Text(AppStrings.needAvatarBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(AppStrings.cancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(AppStrings.createAvatar)),
        ],
      ),
    );
    if (create == true && mounted) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AvatarScreen()));
    }
  }

  Future<void> _sizeChart(Post p) async {
    final chart = await SizeChartStore.instance.chart(p.shopId, p.garment);
    if (!mounted) return;
    await showSizeChartSheet(context, chart);
  }

  Widget _photos(Post p) {
    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: photos.isEmpty ? 1 : photos.length,
            onPageChanged: (i) => setState(() => page = i),
            itemBuilder: (_, i) => photos.isEmpty
                ? Container(color: AppColors.blueSoft, child: Icon(Icons.checkroom, size: 64, color: AppColors.blue))
                : Image.memory(photos[i], fit: BoxFit.cover, cacheWidth: (width * dpr).round(), gaplessPlayback: true),
          ),
          if (photos.length > 1)
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < photos.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == page ? Colors.white : Colors.white54,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = post;
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: missing ? Text(AppStrings.postGone) : const CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(tooltip: AppStrings.share, onPressed: () => SharePost.share(p), icon: const Icon(Icons.share_outlined)),
          SaveButton(post: p),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _photos(p),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => ShopProfileScreen(shopId: p.shopId))),
                  child: Row(
                    children: [
                      Text(p.shopName, style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w600)),
                      VerifiedBadge(shopId: p.shopId),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(p.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.navy)),
                const SizedBox(height: 4),
                Text(AppStrings.price(p.priceNpr),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.blue)),
                const SizedBox(height: 14),
                // US-062: my size near the top.
                SizeAdviceCard(post: p),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(AppStrings.sizes, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                    const Spacer(),
                    // US-066: the shop's own chart, or NAAP's standard one.
                    TextButton(onPressed: () => _sizeChart(p), child: Text(AppStrings.sizeChart)),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in p.sizes)
                      Chip(
                        label: Text(p.isSoldOut(s) ? '$s · ${AppStrings.soldOut}' : s),
                        backgroundColor: p.isSoldOut(s) ? AppColors.border : AppColors.blueSoft,
                      ),
                  ],
                ),
                _detail(AppStrings.fabric, p.fabric),
                _detail(AppStrings.care, p.care),
                _detail(AppStrings.caption, p.caption),
                if (p.garmentCm.isNotEmpty)
                  _detail(
                    AppStrings.garmentMeasurements,
                    [for (final e in p.garmentCm.entries) '${AppStrings.garmentPartName(e.key)} ${e.value.toStringAsFixed(1)} cm']
                        .join(' · '),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    LikeButton(post: p),
                    TextButton.icon(
                      onPressed: () => showCommentsSheet(context, p),
                      icon: Icon(Icons.mode_comment_outlined, color: AppColors.textSecondary),
                      label: Text(AppStrings.comments, style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      // AC4: always visible at the bottom.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: _tryOn, child: Text(AppStrings.tryOn))),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: p.isAllSoldOut ? null : _comingSoon,
                  child: Text(p.isAllSoldOut ? AppStrings.soldOut : AppStrings.addToBag),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
