import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import 'cloud.dart';

/// US-021: notifications per account, saved in Firestore at
/// users/{uid}/notifications/{id} and read newest first.
///
/// Firestore sorts on createdAt, so the app never sorts. [unread] is a live
/// count the bell listens to, so the dot appears and disappears without Home
/// reloading.
///
/// A new account gets three sample notifications the first time. Later, push
/// messages or a server can add more through [add].
class NotificationStore {
  NotificationStore._();
  static final NotificationStore instance = NotificationStore._();

  final ValueNotifier<int> unread = ValueNotifier<int>(0);

  Future<List<AppNotification>> load(String email, {DateTime? now}) async {
    final col = Cloud.userDoc()?.collection('notifications');
    if (col == null) return [];
    final docs = await Cloud.query(col.orderBy('createdAt', descending: true));
    var list = [for (final d in docs) AppNotification.fromJson(d.data())];
    if (list.isEmpty) {
      list = _samples(now ?? DateTime.now());
      final batch = Cloud.db.batch();
      for (final n in list) {
        batch.set(col.doc(n.id), n.toJson());
      }
      Cloud.write(batch.commit(), 'sample notifications');
    }
    unread.value = list.where((n) => !n.read).length;
    return list;
  }

  /// Adds one notification. It shows first because it is the newest.
  Future<void> add(String email, AppNotification n) async {
    final col = Cloud.userDoc()?.collection('notifications');
    if (col == null) return;
    Cloud.write(col.doc(n.id).set(n.toJson()), 'notification');
    unread.value++;
  }

  Future<void> markRead(String email, String id) async {
    final col = Cloud.userDoc()?.collection('notifications');
    if (col == null) return;
    Cloud.write(col.doc(id).update({'read': true}), 'mark read');
    final list = await load(email);
    unread.value = list.where((n) => !n.read).length;
  }

  List<AppNotification> _samples(DateTime now) => [
        AppNotification(
            id: 'n3',
            kind: NotificationKind.newArrival,
            productId: 'p14',
            createdAt: now.subtract(const Duration(minutes: 20))),
        AppNotification(
            id: 'n2',
            kind: NotificationKind.priceDrop,
            productId: 'p02',
            createdAt: now.subtract(const Duration(hours: 3))),
        AppNotification(
            id: 'n1',
            kind: NotificationKind.backInStock,
            productId: 'p13',
            createdAt: now.subtract(const Duration(days: 1))),
      ];
}
