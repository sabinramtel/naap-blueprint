import 'package:flutter/foundation.dart';

import '../models/measurements.dart';
import '../models/post.dart';
import '../utils/fit_map.dart';
import '../utils/size_recommender.dart';
import 'auth_service.dart';
import 'family_store.dart';
import 'measurement_store.dart';
import 'profile_store.dart';
import 'size_chart_store.dart';

/// Size advice for products (US-062, US-063, US-067, US-068).
///
/// The measurements and preferred fit of whoever I'm shopping for are read
/// once and kept in memory, and the shop's size chart comes from
/// SizeChartStore. So a feed card works out its size with no reads at all:
/// O(sizes) per post.
///
/// When the measurements, the fit or the family member change, everything is
/// read again and [revision] goes up, so open screens update within a second
/// (US-067 AC2).
class SizeAdvice {
  SizeAdvice._() {
    MeasurementStore.instance.revision.addListener(_reload);
    ProfileStore.instance.revision.addListener(_reload);
    FamilyStore.instance.revision.addListener(_reload);
  }
  static final SizeAdvice instance = SizeAdvice._();

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Measurements? _measurements;
  FitPreference _fit = FitPreference.regular;
  Future<void>? _loading;

  Measurements? get measurements => _measurements;
  FitPreference get fit => _fit;

  /// Reads the measurements and fit once; later calls return at once.
  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    final email = AuthService.instance.currentUser?.email ?? '';
    final (profile, m) = await (
      ProfileStore.instance.load(email),
      MeasurementStore.instance.load(email),
    ).wait;
    // US-062 AC4: with no scan yet but a height, sizes are estimated from it.
    final height = profile?.heightCm;
    _measurements = m ?? (height == null ? null : Measurements.sample(height));
    _fit = FitPreferenceCode.fromCode(profile?.fit);
    revision.value++;
  }

  void _reload() {
    _loading = null;
    load();
  }

  /// Advice for a post with what is in memory now, or null when there are
  /// no measurements yet (US-062 AC4) or the post lists no sizes we know.
  SizeAdviceResult? forPost(Post post) {
    final m = _measurements;
    if (m == null) return null;
    return FitMap.recommend(
      garment: post.garment,
      measurements: m,
      chart: SizeChartStore.instance.chartNow(post.shopId, post.garment),
      fit: _fit,
      offered: post.sizes.isEmpty ? null : post.sizes,
    );
  }

  /// Waits for the measurements and the shop's chart, then gives the advice.
  Future<SizeAdviceResult?> forPostLoaded(Post post) async {
    await Future.wait([load(), SizeChartStore.instance.load(post.shopId)]);
    return forPost(post);
  }

  /// How one chosen size fits each body area (US-064 AC1, AC3).
  List<AreaResult> areasFor(Post post, String size) {
    final m = _measurements;
    if (m == null) return const [];
    final row = SizeChartStore.instance.chartNow(post.shopId, post.garment).row(size);
    if (row == null) return const [];
    return FitMap.areas(post.garment, m, row);
  }

  /// US-063 AC3: my recommended size is listed but sold out.
  bool mySizeSoldOut(Post post) {
    final advice = forPost(post);
    return advice != null && post.isSoldOut(advice.size);
  }

  /// Forgets everything, on log out.
  void clear() {
    _measurements = null;
    _fit = FitPreference.regular;
    _loading = null;
  }
}
