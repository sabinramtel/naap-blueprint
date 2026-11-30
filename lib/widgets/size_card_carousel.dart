import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/home_repository.dart';
import '../utils/size_recommender.dart';
import 'page_dots.dart';
import 'size_profile_card.dart';

/// US-026: swipe between size cards in the order tops, jeans, dresses.
/// Dots show the current card. With only one kind of size there are no dots
/// and the card doesn't slide. The last card viewed is remembered per account.
class SizeCardCarousel extends StatefulWidget {
  final HomeData data;
  final VoidCallback onOpenMeasurements;

  const SizeCardCarousel({super.key, required this.data, required this.onOpenMeasurements});

  static const double height = 196;

  @override
  State<SizeCardCarousel> createState() => _SizeCardCarouselState();
}

class _SizeCardCarouselState extends State<SizeCardCarousel> {
  PageController? controller;
  int page = 0;

  /// Only kinds of clothing we have a size for, in the fixed order.
  List<Garment> get kinds => [
        for (final g in const [Garment.top, Garment.jeans, Garment.dress])
          if (widget.data.sizeFor(g) != null) g,
      ];

  String get _key => 'naap_size_card_${AuthService.instance.currentUser?.email.toLowerCase() ?? ''}';

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    final i = kinds.indexWhere((g) => g.name == saved);
    if (!mounted) return;
    setState(() {
      page = i < 0 ? 0 : i;
      controller = PageController(initialPage: page);
    });
  }

  Future<void> _remember(int i) async {
    setState(() => page = i);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, kinds[i].name);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = kinds;
    final c = controller;
    if (c == null || list.isEmpty) return const SizedBox(height: SizeCardCarousel.height);
    final slides = list.length > 1;
    return Column(
      children: [
        SizedBox(
          height: SizeCardCarousel.height,
          child: PageView.builder(
            controller: c,
            itemCount: list.length,
            physics: slides ? const PageScrollPhysics() : const NeverScrollableScrollPhysics(),
            onPageChanged: _remember,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: SizeProfileCard(data: widget.data, garment: list[i], onTap: widget.onOpenMeasurements),
            ),
          ),
        ),
        if (slides) ...[
          const SizedBox(height: 10),
          PageDots(count: list.length, current: page.clamp(0, list.length - 1)),
        ],
      ],
    );
  }
}
