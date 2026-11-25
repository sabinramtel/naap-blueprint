import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../screens/notifications_screen.dart';
import '../services/auth_service.dart';
import '../services/notification_store.dart';

/// US-021: bell on Home with a dot while anything is unread.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void initState() {
    super.initState();
    // Loading fills in the unread count the bell listens to.
    NotificationStore.instance.load(AuthService.instance.currentUser?.email ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NotificationStore.instance.unread,
      builder: (context, count, _) => IconButton(
        tooltip: count > 0 ? AppStrings.unreadCount(count) : AppStrings.notifications,
        onPressed: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        icon: Badge(
          isLabelVisible: count > 0,
          smallSize: 10,
          backgroundColor: AppColors.error,
          child: const Icon(Icons.notifications_none, color: AppColors.navy),
        ),
      ),
    );
  }
}
