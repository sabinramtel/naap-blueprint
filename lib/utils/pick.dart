import '../constants/app_strings.dart';
import '../models/measurements.dart';
import '../models/product.dart';

enum Garment { top, jeans, dress }

class FitPreference {
  final String code;
  final String label;
  const FitPreference(this.code, this.label);

  static final slim = FitPreference('slim', AppStrings.fitSlim);
  static final regular = FitPreference('regular', AppStrings.fitRegular);
  static final relaxed = FitPreference('relaxed', AppStrings.fitRelaxed);
}

class FitPreferenceCode {
  FitPreferenceCode._();
  static FitPreference fromCode(String? code) {
    switch (code) {
      case 'slim':
        return FitPreference.slim;
      case 'relaxed':
        return FitPreference.relaxed;
      default:
        return FitPreference.regular;
    }
  }
}

class SizeChart {
  final List<String> sizes;
  const SizeChart(this.sizes);
}

class SizeRecommender {
  SizeRecommender._();

  static const charts = {
    Garment.top: SizeChart(['XS', 'S', 'M', 'L', 'XL', 'XXL']),
    Garment.jeans: SizeChart(['28', '30', '32', '34', '36', '38']),
    Garment.dress: SizeChart(['XS', 'S', 'M', 'L', 'XL']),
  };

  static String recommend(Garment garment, Measurements measurements, FitPreference fit, {num brandOffsetCm = 0}) {
    double val = 0;
    switch (garment) {
      case Garment.top:
        val = measurements.chest;
        break;
      case Garment.jeans:
        val = measurements.waist;
        break;
      case Garment.dress:
        val = measurements.hip;
        break;
    }
    val += brandOffsetCm;
    final chart = charts[garment]!;
    if (chart.sizes.isEmpty) return 'M';
    int index = (val / 10).floor().clamp(0, chart.sizes.length - 1);
    return chart.sizes[index];
  }
}

/// US-020: chooses the "Picked for you" row.
///
/// Each product gets a score: how many of its style tags the user picked
/// (Set lookups, O(1) each). Products are sorted by score, then popularity.
/// Sorting n products is O(n log n); n is small (the catalogue page).
///
/// With no styles chosen everything scores 0, so the row becomes the most
/// popular items (US-014: "Home shows popular items").
class Picks {
  Picks._();

  static const int minimum = 6;

  static List<Product> forUser(List<Product> products, Set<String> styles, {int limit = 10}) {
    int score(Product p) {
      var s = 0;
      for (final tag in p.styles) {
        if (styles.contains(tag)) s++;
      }
      return s;
    }

    final scored = [for (final p in products) (product: p, score: score(p))];
    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : b.product.popularity.compareTo(a.product.popularity);
    });
    // Matching items come first; others fill the row up to at least [minimum].
    final count = limit < minimum ? minimum : limit;
    return [for (final e in scored.take(count)) e.product];
  }
}
