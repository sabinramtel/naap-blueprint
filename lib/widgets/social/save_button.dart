import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../services/saved_store.dart';

/// US-055: the heart. Tap to save, tap again to remove, and a short message
/// confirms each one (AC4). The state is an O(1) lookup in SavedStore.
class SaveButton extends StatefulWidget {
  final Post post;

  const SaveButton({super.key, required this.post});

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton> {
  @override
  void initState() {
    super.initState();
    SavedStore.instance.revision.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    SavedStore.instance.revision.removeListener(_changed);
    super.dispose();
  }

  Future<void> _tap() async {
    final saved = await SavedStore.instance.toggle(widget.post);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(saved ? AppStrings.addedToSaved : AppStrings.removedFromSaved),
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final saved = SavedStore.instance.isSaved(widget.post.id);
    return IconButton(
      tooltip: saved ? AppStrings.removeFromSaved : AppStrings.save,
      onPressed: _tap,
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? AppColors.error : AppColors.textSecondary),
    );
  }
}
