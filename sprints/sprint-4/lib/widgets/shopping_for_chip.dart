import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/family_member.dart';
import '../services/auth_service.dart';
import '../services/family_store.dart';
import '../screens/family_screen.dart';

/// US-043: shows who the app is shopping for, on Home's top bar.
/// Tapping it lets the person switch to a family member or back to themselves.
/// Home's sizes and picks follow, because the stores read the chosen person.
class ShoppingForChip extends StatefulWidget {
  const ShoppingForChip({super.key});

  @override
  State<ShoppingForChip> createState() => _ShoppingForChipState();
}

class _ShoppingForChipState extends State<ShoppingForChip> {
  FamilyMember? active;
  List<FamilyMember> members = [];

  String get _email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    FamilyStore.instance.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    FamilyStore.instance.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final list = await FamilyStore.instance.load(_email);
    final now = await FamilyStore.instance.active(_email);
    if (mounted) {
      setState(() {
        members = list;
        active = now;
      });
    }
  }

  Future<void> _pick() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(AppStrings.shoppingFor, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            _option(sheet, null, AppStrings.me),
            for (final m in members) _option(sheet, m.id, m.name, subtitle: AppStrings.relationName(m.relation)),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.group_add_outlined),
              title: Text(AppStrings.manageFamily),
              onTap: () {
                Navigator.pop(sheet);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FamilyScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext sheet, String? id, String name, {String? subtitle}) {
    final selected = active?.id == id;
    return ListTile(
      leading: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? AppColors.blue : AppColors.textSecondary),
      title: Text(name),
      subtitle: subtitle == null ? null : Text(subtitle),
      onTap: () {
        Navigator.pop(sheet);
        FamilyStore.instance.setActive(_email, id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = active?.name ?? AppStrings.me;
    return Tooltip(
      message: AppStrings.shoppingFor,
      child: ActionChip(
        avatar: const Icon(Icons.person_outline, size: 18, color: AppColors.navy),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 90),
          child: Text(name, overflow: TextOverflow.ellipsis),
        ),
        onPressed: _pick,
      ),
    );
  }
}
