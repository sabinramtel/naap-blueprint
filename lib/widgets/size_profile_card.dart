import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../services/home_repository.dart';
import '../utils/fit_labels.dart';
import '../utils/size_recommender.dart';

/// US-017: the user's size for one kind of clothing (tops, jeans or dresses).
/// Home shows one card per kind in SizeCardCarousel (US-026). Tapping a card
/// opens every measurement. Size labels (S, M, 32) are the same in both languages.
class SizeProfileCard extends StatelessWidget {
  final HomeData data;
  final Garment garment;
  final VoidCallback onTap;

  const SizeProfileCard({super.key, required this.data, required this.garment, required this.onTap});

  static String labelFor(Garment garment) {
    switch (garment) {
      case Garment.top:
        return AppStrings.tops;
      case Garment.jeans:
        return AppStrings.jeans;
      case Garment.dress:
        return AppStrings.dresses;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sample = data.measurements?.isSample ?? false;
    final size = data.sizeFor(garment) ?? '-';
    final label = labelFor(garment);
    return Semantics(
      button: true,
      label: '$label $size. ${AppStrings.seeAllMeasurements}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.navy, AppColors.blue]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(AppStrings.yourSizes,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                    child: Text(AppStrings.fitLabel(data.fit.label),
                        style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(size, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 18)),
                  ),
                ],
              ),
              if (sample)
                Text(AppStrings.sampleNote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(AppStrings.seeAllMeasurements,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
