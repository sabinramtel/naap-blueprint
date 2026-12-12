import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../data/help_questions.dart';
import '../services/cloud.dart';
import '../widgets/primary_button.dart';

/// US-023: common questions with search, and a feedback form.
/// The Send button stays disabled until something is typed.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final searchController = TextEditingController();
  final feedbackController = TextEditingController();
  List<HelpQuestion> shown = HelpQuestions.all;
  bool sending = false;

  Future<void> _send() async {
    final text = feedbackController.text.trim();
    if (text.isEmpty) return;
    setState(() => sending = true);
    // Goes to the team's feedback list in Firestore.
    Cloud.sendToTeam('feedback', {'text': text});
    if (!mounted) return;
    feedbackController.clear();
    setState(() => sending = false);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.feedbackThanks)));
  }

  @override
  void dispose() {
    searchController.dispose();
    feedbackController.dispose();
    super.dispose();
  }

  InputDecoration _box(String hint, {Widget? prefix}) => InputDecoration(
    hintText: hint,
    prefixIcon: prefix,
    filled: true,
    fillColor: AppColors.card,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.helpAndFeedback)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(AppStrings.commonQuestions,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 10),
          TextField(
            controller: searchController,
            onChanged: (text) => setState(() => shown = HelpQuestions.search(text)),
            decoration: _box(AppStrings.searchHelp, prefix: const Icon(Icons.search)),
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(AppStrings.noHelpMatch, style: const TextStyle(color: AppColors.textSecondary)),
            ),
          for (final h in shown)
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 4),
              childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              expandedAlignment: Alignment.centerLeft,
              title: Text(h.question, style: const TextStyle(fontWeight: FontWeight.w600)),
              children: [Text(h.answer, style: const TextStyle(color: AppColors.textSecondary, height: 1.4))],
            ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => HomeGuideScreen.show(context),
            icon: const Icon(Icons.slideshow_outlined),
            label: Text(AppStrings.replayGuide),
          ),
          const SizedBox(height: 20),
          Text(AppStrings.sendFeedback,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 10),
          TextField(
            controller: feedbackController,
            minLines: 4,
            maxLines: 8,
            maxLength: 1000,
            onChanged: (_) => setState(() {}), // turns Send on and off
            decoration: _box(AppStrings.feedbackHint),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: AppStrings.send,
            loading: sending,
            onPressed: feedbackController.text.trim().isEmpty ? null : _send,
          ),
        ],
      ),
    );
  }
}

class HomeGuideScreen {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Guide'),
        content: const Text('App guide and instructions.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}
