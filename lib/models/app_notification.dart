import '../constants/app_strings.dart';
import '../data/catalog.dart';

enum NotificationKind { priceDrop, backInStock, newArrival }

/// One notification (US-021). Only the kind and product are stored; the text is
/// built when shown, so it follows the current language.
class AppNotification {
  final String id;
  final NotificationKind kind;
  final String productId;
  final DateTime createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.kind,
    required this.productId,
    required this.createdAt,
    this.read = false,
  });

  AppNotification markRead() =>
      AppNotification(id: id, kind: kind, productId: productId, createdAt: createdAt, read: true);

  String get title {
    final item = Catalog.byId(productId)?.name ?? '';
    switch (kind) {
      case NotificationKind.priceDrop:
        return AppStrings.priceDropTitle(item);
      case NotificationKind.backInStock:
        return AppStrings.backInStockTitle(item);
      case NotificationKind.newArrival:
        return AppStrings.newArrivalTitle;
    }
  }

  String get body {
    switch (kind) {
      case NotificationKind.priceDrop:
        return AppStrings.priceDropBody;
      case NotificationKind.backInStock:
        return AppStrings.backInStockBody;
      case NotificationKind.newArrival:
        return AppStrings.newArrivalBody;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'productId': productId,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        kind: NotificationKind.values.byName(json['kind'] as String),
        productId: json['productId'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
        read: (json['read'] as bool?) ?? false,
      );
}
