import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../services/saved_store.dart';
import 'post_screen.dart';

/// US-056: the Saved tab. Saved items in a grid with photo, name, price and
/// sizes (AC1), a message and a button when empty (AC2), a price drop with
/// the old price crossed out (AC3) and Sold out when every size is gone (AC4).
class SavedScreen extends StatefulWidget {
  final ScrollController scrollController;

  /// Opens Home, for the "Explore clothes" button when nothing is saved.
  final VoidCallback onExplore;

  const SavedScreen({super.key, required this.scrollController, required this.onExplore});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<SavedItem>? items;

  @override
  void initState() {
    super.initState();
    SavedStore.instance.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    SavedStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final list = await SavedStore.instance.items();
    if (mounted) setState(() => items = list);
  }

  @override
  Widget build(BuildContext context) {
    final list = items;
    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    Widget body;
    if (list == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (list.isEmpty) {
      body = ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 60),
          Icon(Icons.favorite_border, size: 56, color: AppColors.blue),
          const SizedBox(height: 16),
          Text(AppStrings.nothingSaved,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 8),
          Text(AppStrings.nothingSavedHelp, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          Center(child: FilledButton(onPressed: widget.onExplore, child: Text(AppStrings.exploreClothes))),
        ],
      );
    } else {
      body = GridView.builder(
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.6,
        ),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final item = list[i];
          final p = item.post;
          final bytes = p.coverBytes;
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostScreen(postId: p.id))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        bytes == null
                            ? Container(color: AppColors.blueSoft, child: Icon(Icons.checkroom, color: AppColors.blue))
                            : Image.memory(bytes, fit: BoxFit.cover, cacheWidth: (width / 2 * dpr).round()),
                        if (p.isAllSoldOut)
                          Container(
                            color: Colors.black45,
                            alignment: Alignment.center,
                            child: Text(AppStrings.soldOut,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    Text(AppStrings.price(p.priceNpr), style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
                    if (item.priceDropped) ...[
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.price(item.savedPriceNpr),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(p.sizes.join(' · '), maxLines: 1, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tabSaved)),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }
}
