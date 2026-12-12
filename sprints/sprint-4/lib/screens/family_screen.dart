import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/family_member.dart';
import '../services/auth_service.dart';
import '../services/family_store.dart';
import '../services/scan_flow.dart';
import '../widgets/primary_button.dart';

/// US-043: family profiles. Add a person with their name, relationship and
/// height, choose them to shop for or scan them, and delete them with all
/// their data.
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  List<FamilyMember> members = [];
  String? activeId;
  bool loading = true;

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
    final active = await FamilyStore.instance.active(_email);
    if (!mounted) return;
    setState(() {
      members = list;
      activeId = active?.id;
      loading = false;
    });
  }

  Future<void> _add() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddPersonSheet(email: _email),
    );
    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.personAdded)));
    }
  }

  Future<void> _choose(String? id, String name) async {
    await FamilyStore.instance.setActive(_email, id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.nowShoppingFor(name))));
  }

  Future<void> _scan(FamilyMember m) async {
    // The scan saves under whoever is chosen, so choose them first.
    await FamilyStore.instance.setActive(_email, m.id);
    if (mounted) await ScanFlow.start(context);
  }

  Future<void> _delete(FamilyMember m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.deletePersonTitle(m.name)),
        content: Text(AppStrings.deletePersonBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.delete, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok == true) await FamilyStore.instance.remove(_email, m.id);
  }

  @override
  Widget build(BuildContext context) {
    final me = AuthService.instance.currentUser?.name ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.familyProfiles)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(AppStrings.addPerson),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                Text(AppStrings.familyHelp, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                _PersonTile(
                  title: '${AppStrings.me} ($me)',
                  subtitle: null,
                  selected: activeId == null,
                  onTap: () => _choose(null, AppStrings.me),
                ),
                if (members.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Text(AppStrings.noFamilyYet,
                        textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                  ),
                for (final m in members)
                  _PersonTile(
                    title: m.name,
                    subtitle: '${AppStrings.relationName(m.relation)} · ${m.heightCm} cm',
                    selected: activeId == m.id,
                    onTap: () => _choose(m.id, m.name),
                    onScan: () => _scan(m),
                    onDelete: () => _delete(m),
                  ),
              ],
            ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onScan;
  final VoidCallback? onDelete;

  const _PersonTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.onScan,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: selected ? AppColors.blueSoft : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? AppColors.blue : AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(selected ? Icons.check_circle : Icons.person_outline,
            color: selected ? AppColors.blue : AppColors.textSecondary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: onScan == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(tooltip: AppStrings.scanThisPerson, icon: const Icon(Icons.accessibility_new), onPressed: onScan),
                  IconButton(tooltip: AppStrings.delete, icon: const Icon(Icons.delete_outline), onPressed: onDelete),
                ],
              ),
      ),
    );
  }
}

class _AddPersonSheet extends StatefulWidget {
  final String email;

  const _AddPersonSheet({required this.email});

  @override
  State<_AddPersonSheet> createState() => _AddPersonSheetState();
}

class _AddPersonSheetState extends State<_AddPersonSheet> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final height = TextEditingController();
  Relation relation = Relation.spouse;
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    height.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    await FamilyStore.instance.add(
      widget.email,
      name: name.text,
      relation: relation,
      heightCm: int.parse(height.text.trim()),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.addPerson, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: AppStrings.fullName, border: const OutlineInputBorder()),
              validator: (v) => (v ?? '').trim().isEmpty ? AppStrings.enterPersonName : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<Relation>(
              initialValue: relation,
              decoration: InputDecoration(labelText: AppStrings.relationship, border: const OutlineInputBorder()),
              items: [
                for (final r in Relation.values) DropdownMenuItem(value: r, child: Text(AppStrings.relationName(r))),
              ],
              onChanged: (r) => setState(() => relation = r ?? relation),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: height,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: AppStrings.height,
                suffixText: 'cm',
                helperText: AppStrings.familyHeightHelp,
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                final cm = int.tryParse((v ?? '').trim());
                return cm == null || !FamilyMember.isHeightValid(cm) ? AppStrings.familyHeightRange : null;
              },
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: AppStrings.save, loading: saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
