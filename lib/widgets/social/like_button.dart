import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../services/social_store.dart';

/// US-054: the like button with its count. Tap to like, tap again to remove
/// the like. The count changes at once on the phone, and the counter on the
/// post goes up or down by one in Firestore.
class LikeButton extends StatefulWidget {
  final Post post;

  const LikeButton({super.key, required this.post});

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  late int count = widget.post.likes;
  late bool liked = SocialStore.instance.isLiked(widget.post.id);

  @override
  void didUpdateWidget(LikeButton old) {
    super.didUpdateWidget(old);
    if (old.post.id != widget.post.id) {
      count = widget.post.likes;
      liked = SocialStore.instance.isLiked(widget.post.id);
    }
  }

  Future<void> _tap() async {
    final now = await SocialStore.instance.toggleLike(widget.post.id);
    if (!mounted) return;
    setState(() {
      liked = now;
      count = (count + (now ? 1 : -1)).clamp(0, 1 << 31);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: liked,
      label: AppStrings.likeCount(count),
      child: TextButton.icon(
        onPressed: _tap,
        icon: Icon(liked ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
            color: liked ? AppColors.blue : AppColors.textSecondary),
        label: Text('$count', style: TextStyle(color: AppColors.textSecondary)),
      ),
    );
  }
}
