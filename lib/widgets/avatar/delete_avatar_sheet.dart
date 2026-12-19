import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/avatar_store.dart';

/// US-074: deleting my avatar asks first (AC1). Delete removes it from the
/// phone and the server (AC2); Cancel deletes nothing (AC4). Returns true
/// when it was deleted.
Future<bool> showDeleteAvatarSheet(BuildContext context) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.delete_outline, size: 44, color: AppColors.error),
            const SizedBox(height: 10),
            Text(AppStrings.deleteAvatarTitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 8),
            Text(AppStrings.deleteAvatarBody,
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppStrings.deleteAvatar),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(AppStrings.cancel)),
          ],
        ),
      ),
    ),
  );
  if (confirmed != true) return false;
  await AvatarStore.instance.delete();
  return true;
}
