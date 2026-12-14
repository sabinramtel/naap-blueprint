import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../../services/follow_store.dart';

/// US-053: Follow / Following. Tapping Following asks first, then unfollows (AC3).
/// The state comes from FollowStore's Set, so it's an O(1) check.
class FollowButton extends StatefulWidget {
  final String shopId;
  final String shopName;

  const FollowButton({super.key, required this.shopId, required this.shopName});

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  @override
  void initState() {
    super.initState();
    FollowStore.instance.revision.addListener(_changed);
    FollowStore.instance.load().then((_) => _changed());
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FollowStore.instance.revision.removeListener(_changed);
    super.dispose();
  }

  Future<void> _tap() async {
    final following = FollowStore.instance.isFollowing(widget.shopId);
    if (following) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.unfollowShop(widget.shopName)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.cancel)),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.unfollow)),
          ],
        ),
      );
      if (sure != true) return;
    }
    await FollowStore.instance.toggle(widget.shopId, widget.shopName);
  }

  @override
  Widget build(BuildContext context) {
    final following = FollowStore.instance.isFollowing(widget.shopId);
    return following
        ? OutlinedButton(onPressed: _tap, child: Text(AppStrings.following))
        : FilledButton(onPressed: _tap, child: Text(AppStrings.follow));
  }
}
