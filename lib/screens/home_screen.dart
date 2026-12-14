import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../services/auth_service.dart';
import '../services/connectivity_check.dart';
import '../services/home_repository.dart';
import '../services/measurement_store.dart';
import '../services/profile_store.dart';
import '../widgets/home_shortcuts.dart';
import '../widgets/notification_bell.dart';
import '../widgets/offline_banner.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner.dart';
import '../widgets/shopping_for_chip.dart';
import '../widgets/size_card_carousel.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/social/feed_section.dart';
import '../widgets/start_scan_card.dart';
import 'body_scan_intro_screen.dart';
import 'measurements_screen.dart';
import 'product_screen.dart';

/// The Home tab.
/// US-017: size cards, or a scan card before any measurements; placeholders while loading.
/// US-026: the size cards swipe (SizeCardCarousel). US-025: the offers banner (PromoBanner).
/// US-020: "Picked for you" row.
/// US-022: content from the phone first, offline banner, pull to refresh.
/// The bell (US-021) and the shortcuts (US-019) are Unish's widgets placed here.
/// US-052: the shops' feed sits under everything else and loads as you scroll.
class HomeScreen extends StatefulWidget {
  final ScrollController scrollController;
  final VoidCallback onOpenTryOn;

  const HomeScreen({super.key, required this.scrollController, required this.onOpenTryOn});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeData? data;
  bool offline = false;
  final feedKey = GlobalKey<FeedSectionState>();

  String get email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    // Reload when the fit, styles or measurements change elsewhere in the app.
    ProfileStore.instance.revision.addListener(_load);
    MeasurementStore.instance.revision.addListener(_load);
    _load();
  }

  /// Phone data and the online check run at the same time. The content shows
  /// as soon as the phone data is ready; the banner appears when the check ends.
  Future<void> _load() async {
    final online = ConnectivityCheck.isOnline().then((on) {
      if (mounted) setState(() => offline = !on);
    });
    final d = await HomeRepository.load(email);
    if (mounted) setState(() => data = d);
    await online;
  }

  @override
  void dispose() {
    ProfileStore.instance.revision.removeListener(_load);
    MeasurementStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  void _openScan() =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BodyScanIntroScreen()));

  Widget _sizeSection() {
    final d = data;
    if (d == null) return const SkeletonBox(height: SizeCardCarousel.height, radius: 22);
    final m = d.measurements;
    if (m == null) return StartScanCard(onStart: _openScan);
    return SizeCardCarousel(
      data: d,
      onOpenMeasurements: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => MeasurementsScreen(measurements: m))),
    );
  }

  Widget _picksSection() {
    final d = data;
    const rowHeight = 250.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d == null || d.hasStyles ? AppStrings.pickedForYou : AppStrings.popularNow,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
        const SizedBox(height: 10),
        SizedBox(
          height: rowHeight,
          child: d == null
              ? ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, __) => const SkeletonBox(width: ProductCard.width, height: rowHeight),
                )
              : ListView.separated(
                  // Builds only the cards on screen, so the row stays light.
                  scrollDirection: Axis.horizontal,
                  itemCount: d.picks.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final product = d.picks[i];
                    return ProductCard(
                      product: product,
                      recommendedSize: d.sizeForProduct(product),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => ProductScreen(product: product))),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = data?.profile?.name ?? AuthService.instance.currentUser?.name ?? '';
    final firstName = name.trim().split(' ').first;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.hi(firstName), style: const TextStyle(fontWeight: FontWeight.w700)),
        // US-043: who the sizes and picks are for.
        actions: const [ShoppingForChip(), SizedBox(width: 4), NotificationBell(), SizedBox(width: 8)],
      ),
      body: RefreshIndicator(
        onRefresh: () => Future.wait([_load(), feedKey.currentState?.refresh() ?? Future.value()]),
        // A CustomScrollView, so the feed below can build its cards lazily.
        child: CustomScrollView(
          controller: widget.scrollController,
          physics: const AlwaysScrollableScrollPhysics(), // pull to refresh works even when short
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              sliver: SliverList.list(
                children: [
                  if (offline) ...[const OfflineBanner(), const SizedBox(height: 12)],
                  _sizeSection(),
                  const SizedBox(height: 18),
                  HomeShortcuts(onOpenTryOn: widget.onOpenTryOn),
                  const SizedBox(height: 22),
                  const PromoBanner(),
                  const SizedBox(height: 22),
                  _picksSection(),
                  const SizedBox(height: 26),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: FeedSection(key: feedKey, scrollController: widget.scrollController),
            ),
          ],
        ),
      ),
    );
  }
}
