import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../services/follow_store.dart';
import 'shop/shop_profile_screen.dart';

/// US-053 AC4: every shop I follow, newest first, from Profile.
class FollowingScreen extends StatefulWidget {
  const FollowingScreen({super.key});

  @override
  State<FollowingScreen> createState() => _FollowingScreenState();
}

class _FollowingScreenState extends State<FollowingScreen> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    FollowStore.instance.revision.addListener(_changed);
    FollowStore.instance.load().then((_) {
      if (mounted) setState(() => loading = false);
    });
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FollowStore.instance.revision.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shops = FollowStore.instance.following;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.following)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : shops.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(AppStrings.notFollowingYet,
                        textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                  ),
                )
              : ListView.separated(
                  itemCount: shops.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final s = shops[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.blueSoft,
                        child: Icon(Icons.storefront, color: AppColors.blue),
                      ),
                      title: Text(s.name),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => ShopProfileScreen(shopId: s.id))),
                    );
                  },
                ),
    );
  }
}
