import 'dart:async';

import 'package:flutter/material.dart';

import '../data/promos.dart';
import '../screens/collection_screen.dart';
import 'page_dots.dart';

/// US-025: a banner that moves to the next slide every 5 seconds.
///
/// It pauses while a finger is on it and restarts the 5 seconds when the
/// finger lifts. The page count is open-ended and the slide is page % n, so
/// swiping past the last slide goes back to the first (and the other way) with
/// no jump. Only one timer exists at a time.
class PromoBanner extends StatefulWidget {
  const PromoBanner({super.key});

  static const double height = 132;
  static const Duration interval = Duration(seconds: 5);

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final List<Promo> promos = Promos.all;
  late final PageController controller = PageController(initialPage: promos.length * 1000);
  Timer? timer;
  int current = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    timer?.cancel();
    timer = Timer.periodic(PromoBanner.interval, (_) => _advance());
  }

  void _advance() {
    if (!mounted || !controller.hasClients) return;
    final next = (controller.page ?? controller.initialPage).round() + 1;
    if (MediaQuery.of(context).disableAnimations) {
      controller.jumpToPage(next);
    } else {
      controller.animateToPage(next, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
    }
  }

  void _open(Promo promo) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => CollectionScreen(promo: promo)));

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Listener(
          onPointerDown: (_) => timer?.cancel(), // AC: stops while my finger is on it
          onPointerUp: (_) => _start(),
          onPointerCancel: (_) => _start(),
          child: SizedBox(
            height: PromoBanner.height,
            child: PageView.builder(
              controller: controller,
              onPageChanged: (i) => setState(() => current = i % promos.length),
              itemBuilder: (context, i) {
                final promo = promos[i % promos.length];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _open(promo),
                    child: Ink(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Color(promo.colorValue),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(promo.title(),
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(promo.body(), style: const TextStyle(color: Colors.white70)),
                              ],
                            ),
                          ),
                          Icon(promo.icon, color: Colors.white, size: 48),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        PageDots(count: promos.length, current: current),
      ],
    );
  }
}
