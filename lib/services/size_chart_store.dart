import '../models/size_chart.dart';
import '../repo/firebase_repo.dart';
import '../repo/size_chart_repo.dart';
import '../utils/size_recommender.dart';

/// Size charts (US-065, US-066), through SizeChartRepo.
///
/// Each shop's charts are read once and kept in a Map by shop id, so every
/// post from the same shop in the feed reuses them: O(1) after the first read.
/// A shop with no chart for a kind of clothing gets NAAP's standard chart.
class SizeChartStore {
  SizeChartStore._();
  static final SizeChartStore instance = SizeChartStore._();

  final Map<String, Map<Garment, BrandSizeChart>> _cache = {};
  final Map<String, Future<void>> _loading = {};

  /// The chart if it is already in memory, else the standard one. Never waits,
  /// so a feed card can use it straight away.
  BrandSizeChart chartNow(String shopId, Garment garment) =>
      _cache[shopId]?[garment] ?? BrandSizeChart.standard(garment);

  /// True when the shop uploaded its own chart for this kind of clothing.
  bool hasOwn(String shopId, Garment garment) => _cache[shopId]?[garment] != null;

  /// Reads a shop's charts once per session. Calling it again returns the
  /// same future, so a page of 10 posts from one shop costs one read.
  Future<void> load(String shopId) => _loading[shopId] ??= _read(shopId);

  Future<BrandSizeChart> chart(String shopId, Garment garment) async {
    await load(shopId);
    return chartNow(shopId, garment);
  }

  Future<void> _read(String shopId) async {
    final json = await SizeChartRepo.instance.read(shopId);
    final charts = <Garment, BrandSizeChart>{};
    final raw = json?['charts'];
    if (raw is Map) {
      for (final g in Garment.values) {
        final c = raw[g.name];
        if (c is Map) {
          final chart = BrandSizeChart.fromJson(Map<String, dynamic>.from(c));
          if (chart.rows.isNotEmpty) charts[g] = chart;
        }
      }
    }
    _cache[shopId] = charts;
  }

  /// US-065 AC4: saves my shop's chart, used for my products from then on.
  void saveMine(Garment garment, List<SizeChartRow> rows) {
    final id = FirebaseRepo.uid;
    if (id == null) return;
    final chart = BrandSizeChart(rows: rows, updatedAt: DateTime.now());
    SizeChartRepo.instance.save(garment.name, chart.toJson());
    (_cache[id] ??= {})[garment] = chart;
    _loading[id] = Future.value();
  }

  void clear() {
    _cache.clear();
    _loading.clear();
  }
}
