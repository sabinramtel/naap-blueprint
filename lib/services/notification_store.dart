import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';

/// US-021: notifications per account, kept newest first.
///
/// Because the list is always stored in that order, showing it needs no sort.
/// [unread] is a live count the bell listens to, so the dot appears and
/// disappears without Home reloading.
///
/// Local mode adds three sample notifications the first time. With Firebase,
/// push messages would be added through [add] instead.
class NotificationStore {
  NotificationStore._();
  static final NotificationStore instance = NotificationStore._();

  final ValueNotifier<int> unread = ValueNotifier<int>(0);

  String _keyFor(String email) => 'naap_notifications_${email.toLowerCase()}';

  Future<List<AppNotification>> load(String email, {DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(email));
    List<AppNotification> list;
    if (raw == null) {
      list = _samples(now ?? DateTime.now());
      await _write(prefs, email, list);
    } else {
      list = [
        for (final item in jsonDecode(raw) as List) AppNotification.fromJson(item as Map<String, dynamic>),
      ];
    }
    unread.value = list.where((n) => !n.read).length;
    return list;
  }

  /// New notifications go to the front, keeping newest first.
  Future<void> add(String email, AppNotification n) async {
    final list = await load(email);
    final prefs = await SharedPreferences.getInstance();
    await _write(prefs, email, [n, ...list]);
    unread.value++;
  }

  Future<void> markRead(String email, String id) async {
    final list = await load(email);
    final updated = [for (final n in list) n.id == id ? n.markRead() : n];
    final prefs = await SharedPreferences.getInstance();
    await _write(prefs, email, updated);
    unread.value = updated.where((n) => !n.read).length;
  }

  Future<void> _write(SharedPreferences prefs, String email, List<AppNotification> list) =>
      prefs.setString(_keyFor(email), jsonEncode([for (final n in list) n.toJson()]));

  List<AppNotification> _samples(DateTime now) => [
        AppNotification(
            id: 'n3', kind: NotificationKind.newArrival, productId: 'p14', createdAt: now.subtract(const Duration(minutes: 20))),
        AppNotification(
            id: 'n2', kind: NotificationKind.priceDrop, productId: 'p02', createdAt: now.subtract(const Duration(hours: 3))),
        AppNotification(
            id: 'n1', kind: NotificationKind.backInStock, productId: 'p13', createdAt: now.subtract(const Duration(days: 1))),
      ];
}
