import 'package:flutter/material.dart';

import '../constants/app_strings.dart';

/// US-025: the slides in the Home banner. Each one opens a small collection of
/// catalogue products. Sample data until the shop backend exists.
class Promo {
  final String id;
  final String Function() title; // functions so the text follows the language
  final String Function() body;
  final IconData icon;
  final int colorValue;
  final List<String> productIds;

  const Promo({
    required this.id,
    required this.title,
    required this.body,
    required this.icon,
    required this.colorValue,
    required this.productIds,
  });
}

class Promos {
  Promos._();

  static final List<Promo> all = [
    Promo(
      id: 'new',
      title: () => AppStrings.promoNewTitle,
      body: () => AppStrings.promoNewBody,
      icon: Icons.new_releases_outlined,
      colorValue: 0xFF2563EB,
      productIds: const ['p14', 'p13', 'p06', 'p21', 'p15', 'p01'],
    ),
    Promo(
      id: 'festival',
      title: () => AppStrings.promoEthnicTitle,
      body: () => AppStrings.promoEthnicBody,
      icon: Icons.celebration_outlined,
      colorValue: 0xFFBE185D,
      productIds: const ['p04', 'p16', 'p09', 'p22'],
    ),
    Promo(
      id: 'gym',
      title: () => AppStrings.promoSportTitle,
      body: () => AppStrings.promoSportBody,
      icon: Icons.fitness_center,
      colorValue: 0xFF0B1E3F,
      productIds: const ['p05', 'p10', 'p14', 'p19'],
    ),
  ];
}
