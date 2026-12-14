import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_flow.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/profile_store.dart';
import '../utils/date_text.dart';
import '../utils/profile_helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/profile_avatar.dart';

/// US-011: name, date of birth (18+) and an optional photo.
/// The date is typed as DD/MM/YYYY and the slashes fill in by themselves;
/// the calendar button is still there for anyone who prefers to pick it.
/// With [editing] true it is opened from Profile (US-061): Save goes back
/// after saving, and Cancel goes back without saving anything.
class ProfileSetupScreen extends StatefulWidget {
  final bool editing;

  const ProfileSetupScreen({super.key, this.editing = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final dateController = TextEditingController();
  UserProfile? saved;
  DateTime? birthDate;
  String? photoPath;
  String? dateError;
  bool loading = false;

  String get email => AuthService.instance.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    nameController.text = AuthService.instance.currentUser?.name ?? '';
    _load();
  }

  Future<void> _load() async {
    final p = await ProfileStore.instance.load(email);
    if (!mounted || p == null) return;
    setState(() {
      saved = p;
      if (p.name.isNotEmpty) nameController.text = p.name;
      birthDate = p.birthDate;
      if (p.birthDate != null) dateController.text = DateText.show(p.birthDate!);
      photoPath = p.photoPath;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      helpText: AppStrings.dateOfBirth,
      // Typing happens in the field itself, so the picker only shows the calendar.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null) return;
    setState(() {
      birthDate = picked;
      dateController.text = DateText.show(picked);
      dateError = ProfileHelpers.isOldEnough(picked, now) ? null : AppStrings.underAge;
    });
  }

  /// Called on every key press in the date field. Nothing is checked until all
  /// 8 digits are in, so the user isn't told off halfway through typing.
  void _onDateTyped(String text) {
    final now = DateTime.now();
    setState(() {
      if (text.length < DateText.length) {
        birthDate = null;
        dateError = null;
        return;
      }
      final date = DateText.parse(text);
      if (date == null) {
        birthDate = null;
        dateError = AppStrings.invalidDate;
      } else if (date.isAfter(now)) {
        birthDate = null;
        dateError = AppStrings.futureDate;
      } else {
        birthDate = date;
        dateError = ProfileHelpers.isOldEnough(date, now) ? null : AppStrings.underAge;
      }
    });
  }

  /// The picker shrinks the photo to 512 px wide, so we never store a 12 MB camera file.
  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512, imageQuality: 85);
      if (file == null || !mounted) return;
      setState(() => photoPath = file.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppStrings.photoError)));
    }
  }

  Future<void> _continue() async {
    final nameOk = formKey.currentState!.validate();
    final now = DateTime.now();
    setState(() {
      if (birthDate == null) {
        dateError = dateController.text.length == DateText.length
            ? AppStrings.invalidDate
            : AppStrings.pickDateOfBirth;
      } else if (!ProfileHelpers.isOldEnough(birthDate!, now)) {
        dateError = AppStrings.underAge;
      } else {
        dateError = null;
      }
    });
    if (!nameOk || dateError != null) return;

    setState(() => loading = true);
    final base = saved ?? UserProfile(name: nameController.text.trim());
    final profile = base.copyWith(
      name: nameController.text.trim(),
      birthDate: birthDate,
      photoPath: photoPath,
    );
    await ProfileStore.instance.save(email, profile);
    if (!mounted) return;
    setState(() => loading = false);

    await AppFlow.finishStep(context, editing: widget.editing);
  }

  @override
  void dispose() {
    nameController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.editing,
        title: Text(widget.editing ? AppStrings.editProfile : AppFlow.stepLabel(SetupStep.profile)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.aboutYou,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.navy)),
                const SizedBox(height: 24),
                Center(
                  child: GestureDetector(
                    onTap: _pickPhoto,
                    child: Column(
                      children: [
                        ProfileAvatar(name: nameController.text, photoPath: photoPath, radius: 48),
                        const SizedBox(height: 8),
                        Text(AppStrings.addPhoto, style: TextStyle(color: AppColors.blue)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: nameController,
                  label: AppStrings.fullName,
                  icon: Icons.person_outline,
                  validator: Validators.name,
                  onChanged: (_) => setState(() {}), // keeps the initials in step with the name
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: dateController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [DateTextFormatter()],
                  onChanged: _onDateTyped,
                  decoration: InputDecoration(
                    labelText: AppStrings.dateOfBirth,
                    hintText: AppStrings.dateHint,
                    errorText: dateError,
                    errorMaxLines: 2,
                    prefixIcon: Icon(Icons.cake_outlined, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      tooltip: AppStrings.openCalendar,
                      onPressed: _pickDate,
                      icon: Icon(Icons.calendar_month_outlined, color: AppColors.textSecondary),
                    ),
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColors.blue, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                // US-011: during setup, Continue only becomes active once a name and a date are filled in.
                // US-061: when editing, Save stays active so an empty name shows "Enter your name."
                PrimaryButton(
                  label: widget.editing ? AppStrings.save : AppStrings.continueText,
                  loading: loading,
                  onPressed: (widget.editing || nameController.text.trim().isNotEmpty) && birthDate != null
                      ? _continue
                      : null,
                ),
                // US-061: Cancel leaves without saving any change.
                if (widget.editing) ...[
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: AppStrings.cancel,
                    outlined: true,
                    onPressed: loading ? null : () => Navigator.of(context).pop(false),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
