import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../data/catalog.dart';
import '../models/app_notification.dart';
import '../services/auth_service.dart';
import '../services/notification_store.dart';
import 'product_screen.dart';

/// US-021: the notification list, newest at the top. Tapping one marks it
/// read and opens the product it is about.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification>? items;

  String get email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await NotificationStore.instance.load(email);
    if (mounted) setState(() => items = list);
  }

  Future<void> _open(AppNotification n) async {
    await NotificationStore.instance.markRead(email, n.id);
    await _load();
    final product = Catalog.byId(n.productId);
    if (!mounted || product == null) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(product: product)));
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return AppStrings.minutesAgo(d.inMinutes < 1 ? 1 : d.inMinutes);
    if (d.inHours < 24) return AppStrings.hoursAgo(d.inHours);
    return AppStrings.daysAgo(d.inDays);
  }

  IconData _icon(NotificationKind kind) {
    switch (kind) {
      case NotificationKind.priceDrop:
        return Icons.sell_outlined;
      case NotificationKind.backInStock:
        return Icons.inventory_2_outlined;
      case NotificationKind.newArrival:
        return Icons.new_releases_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = items;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.notifications)),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
              ? Center(child: Text(AppStrings.noNotifications, style: const TextStyle(color: AppColors.textSecondary)))
              : ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final n = list[i];
                    return ListTile(
                      onTap: () => _open(n),
                      leading: CircleAvatar(
                        backgroundColor: n.read ? AppColors.background : AppColors.blueSoft,
                        child: Icon(_icon(n.kind), color: AppColors.blue),
                      ),
                      title: Text(n.title,
                          style: TextStyle(fontWeight: n.read ? FontWeight.w400 : FontWeight.w700, color: AppColors.navy)),
                      subtitle: Text('${n.body}\n${_ago(n.createdAt)}'),
                      isThreeLine: true,
                      trailing: n.read
                          ? null
                          : Icon(Icons.circle, size: 10, color: AppColors.blue, semanticLabel: AppStrings.unread),
                    );
                  },
                ),
    );
  }
}
