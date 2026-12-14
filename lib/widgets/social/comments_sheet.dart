import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/comment.dart';
import '../../models/post.dart';
import '../../services/social_store.dart';
import '../../utils/profile_helpers.dart';

/// US-054: comments under a post. Write one and tap Send (AC3); press and
/// hold your own comment to delete it (AC4).
/// The 50 newest comments load when the sheet opens; nothing is read before that.
Future<void> showCommentsSheet(BuildContext context, Post post) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CommentsSheet(post: post),
  );
}

class _CommentsSheet extends StatefulWidget {
  final Post post;
  const _CommentsSheet({required this.post});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final controller = TextEditingController();
  List<Comment>? comments;

  @override
  void initState() {
    super.initState();
    SocialStore.instance.comments(widget.post.id).then((list) {
      if (mounted) setState(() => comments = list);
    });
  }

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    final c = SocialStore.instance.addComment(widget.post.id, text);
    controller.clear();
    setState(() => comments = [c, ...?comments]);
  }

  Future<void> _delete(Comment c) async {
    if (!SocialStore.instance.isMine(c)) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.deleteComment),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.delete)),
        ],
      ),
    );
    if (sure != true) return;
    SocialStore.instance.deleteComment(widget.post.id, c);
    setState(() => comments = [for (final x in comments ?? const <Comment>[]) if (x.id != c.id) x]);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = comments;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Text(AppStrings.comments, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 8),
            Expanded(
              child: list == null
                  ? const Center(child: CircularProgressIndicator())
                  : list.isEmpty
                      ? Center(child: Text(AppStrings.noCommentsYet, style: TextStyle(color: AppColors.textSecondary)))
                      : ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final c = list[i];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.blueSoft,
                                child: Text(ProfileHelpers.initials(c.name), style: TextStyle(color: AppColors.blue)),
                              ),
                              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(c.text),
                              onLongPress: SocialStore.instance.isMine(c) ? () => _delete(c) : null,
                            );
                          },
                        ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        maxLength: 300,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(hintText: AppStrings.writeComment, counterText: ''),
                      ),
                    ),
                    IconButton(tooltip: AppStrings.send, onPressed: _send, icon: Icon(Icons.send, color: AppColors.blue)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
