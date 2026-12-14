import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/post_store.dart';
import '../../services/shop_store.dart';
import '../../widgets/primary_button.dart';

/// US-051 AC3: a shop asks for the verified badge by sending a photo of its
/// PAN or VAT registration. The team checks it in the Firebase console and
/// sets "verified" on the shop; the shop owner can't set it themselves.
class BadgeRequestScreen extends StatefulWidget {
  const BadgeRequestScreen({super.key});

  @override
  State<BadgeRequestScreen> createState() => _BadgeRequestScreenState();
}

class _BadgeRequestScreenState extends State<BadgeRequestScreen> {
  String? document;
  bool sending = false;

  Future<void> _pick() async {
    // 1200 px keeps the registration number readable and the photo small.
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 70);
    if (file == null) return;
    final text = PostStore.instance.encodePhoto(await file.readAsBytes());
    if (!mounted) return;
    if (text == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.photoTooBig)));
      return;
    }
    setState(() => document = text);
  }

  void _send() {
    final d = document;
    if (d == null) return;
    setState(() => sending = true);
    ShopStore.instance.requestBadge(d);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.badgeRequested)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.getVerified)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Icon(Icons.verified, size: 56, color: AppColors.blue),
          const SizedBox(height: 12),
          Text(AppStrings.badgeHelp, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
          const SizedBox(height: 20),
          PrimaryButton(
            label: document == null ? AppStrings.addRegistrationPhoto : AppStrings.photoAdded,
            outlined: true,
            onPressed: _pick,
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: AppStrings.sendRequest, loading: sending, onPressed: document == null ? null : _send),
        ],
      ),
    );
  }
}
