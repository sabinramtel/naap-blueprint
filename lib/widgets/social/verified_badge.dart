import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/shop_store.dart';

/// US-051: the blue tick next to a shop the NAAP team has checked.
///
/// It looks the shop up through ShopStore, which keeps every shop in a Map,
/// so a feed full of posts from the same shop reads that shop once.
/// Tapping the tick explains what was checked (AC2). A shop that isn't
/// checked shows nothing (AC4).
class VerifiedBadge extends StatelessWidget {
  final String shopId;
  final double size;

  const VerifiedBadge({super.key, required this.shopId, this.size = 16});

  void _explain(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.verified, color: AppColors.blue),
              const SizedBox(width: 8),
              Text(AppStrings.verifiedShop, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
            ]),
            const SizedBox(height: 10),
            Text(AppStrings.verifiedExplain, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: ShopStore.instance.byId(shopId),
      builder: (context, snap) {
        if (snap.data?.verified != true) return const SizedBox.shrink();
        return Semantics(
          button: true,
          label: AppStrings.verifiedShop,
          child: InkWell(
            onTap: () => _explain(context),
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(Icons.verified, size: size, color: AppColors.blue),
            ),
          ),
        );
      },
    );
  }
}
