import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../screens/post_screen.dart';
import '../../screens/shop/shop_profile_screen.dart';
import '../../services/size_advice.dart';
import '../../services/size_chart_store.dart';
import '../../utils/share_post.dart';
import 'comments_sheet.dart';
import 'like_button.dart';
import 'report_sheet.dart';
import 'save_button.dart';
import 'verified_badge.dart';

/// US-052: one post in the feed: shop name, photo, caption and price (AC3),
/// with like and comments (US-054), share (US-057), save (US-055) and report
/// (US-059). US-063: the size we recommend, or a nudge to scan, under the price.
///
/// The photo is decoded once per post (Post.coverBytes) and drawn at the
/// card's width (cacheWidth), not the full photo, to keep memory low.
class PostCard extends StatelessWidget {
  final Post post;

  /// Called after the post is reported, so the feed can take it out (US-059 AC2).
  final VoidCallback? onHidden;

  const PostCard({super.key, required this.post, this.onHidden});

  void _openPost(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostScreen(postId: post.id)));

  void _openShop(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShopProfileScreen(shopId: post.shopId)));

  @override
  Widget build(BuildContext context) {
    final bytes = post.coverBytes;
    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: () => _openShop(context),
            leading: CircleAvatar(
              backgroundColor: AppColors.blueSoft,
              child: Icon(Icons.storefront, color: AppColors.blue, size: 20),
            ),
            title: Row(
              children: [
                Flexible(
                  child: Text(post.shopName,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                VerifiedBadge(shopId: post.shopId),
              ],
            ),
            trailing: PopupMenuButton<int>(
              tooltip: AppStrings.more,
              onSelected: (_) async {
                if (await reportPost(context, post)) onHidden?.call();
              },
              itemBuilder: (_) => [PopupMenuItem(value: 0, child: Text(AppStrings.reportPost))],
            ),
          ),
          GestureDetector(
            onTap: () => _openPost(context),
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: bytes == null
                  ? Container(color: AppColors.blueSoft, child: Icon(Icons.checkroom, size: 48, color: AppColors.blue))
                  : Image.memory(bytes, fit: BoxFit.cover, cacheWidth: (width * dpr).round(), gaplessPlayback: true),
            ),
          ),
          Row(
            children: [
              LikeButton(post: post),
              TextButton.icon(
                onPressed: () => showCommentsSheet(context, post),
                icon: Icon(Icons.mode_comment_outlined, color: AppColors.textSecondary),
                label: Text('${post.comments}', style: TextStyle(color: AppColors.textSecondary)),
              ),
              IconButton(
                tooltip: AppStrings.share,
                onPressed: () => SharePost.share(post),
                icon: Icon(Icons.share_outlined, color: AppColors.textSecondary),
              ),
              const Spacer(),
              SaveButton(post: post),
            ],
          ),
          InkWell(
            onTap: () => _openPost(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  const SizedBox(height: 2),
                  Text(AppStrings.price(post.priceNpr),
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.blue)),
                  const SizedBox(height: 6),
                  _YourSize(post: post),
                  if (post.caption.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(post.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// US-063: "Your size M", "Your size sold out" or "Scan to see your size".
/// The advice is worked out from memory (SizeAdvice), so it costs no reads;
/// the shop's chart is read once per shop and the line updates when it arrives.
class _YourSize extends StatefulWidget {
  final Post post;

  const _YourSize({required this.post});

  @override
  State<_YourSize> createState() => _YourSizeState();
}

class _YourSizeState extends State<_YourSize> {
  @override
  void initState() {
    super.initState();
    SizeAdvice.instance.revision.addListener(_changed);
    Future.wait([SizeAdvice.instance.load(), SizeChartStore.instance.load(widget.post.shopId)]).then((_) => _changed());
  }

  @override
  void dispose() {
    SizeAdvice.instance.revision.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final advice = SizeAdvice.instance.forPost(widget.post);
    final IconData icon;
    final String text;
    Color colour = AppColors.navy;
    if (advice == null) {
      icon = Icons.accessibility_new;
      text = AppStrings.scanToSeeYourSize;
      colour = AppColors.textSecondary;
    } else if (widget.post.isSoldOut(advice.size)) {
      icon = Icons.remove_shopping_cart_outlined;
      text = AppStrings.yourSizeSoldOut;
      colour = AppColors.error;
    } else {
      icon = Icons.check_circle_outline;
      text = '${AppStrings.yourSize}: ${advice.size}';
    }
    return Row(
      children: [
        Icon(icon, size: 16, color: colour),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: TextStyle(color: colour, fontWeight: FontWeight.w600))),
      ],
    );
  }
}
