import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../services/shop_store.dart';
import '../../utils/shop_validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'shop_workspace_screen.dart';

/// US-046: register a shop as a business account. The request goes to the
/// NAAP team, and the workspace shows "Waiting for approval" until then.
class ShopSignupScreen extends StatefulWidget {
  const ShopSignupScreen({super.key});

  @override
  State<ShopSignupScreen> createState() => _ShopSignupScreenState();
}

class _ShopSignupScreenState extends State<ShopSignupScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final panController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  bool loading = false;

  Future<void> _submit() async {
    // AC3: a PAN that isn't 9 digits shows an error under the field.
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    await ShopStore.instance.register(
      name: nameController.text,
      pan: panController.text,
      phone: phoneController.text,
      address: addressController.text,
    );
    if (!mounted) return;
    setState(() => loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.requestSent)));
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShopWorkspaceScreen()));
  }

  @override
  void dispose() {
    nameController.dispose();
    panController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.businessAccount)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.businessHelp, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
                const SizedBox(height: 20),
                AppTextField(
                  controller: nameController,
                  label: AppStrings.storeName,
                  icon: Icons.storefront_outlined,
                  validator: ShopValidators.storeName,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: panController,
                  label: AppStrings.panNumber,
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  validator: ShopValidators.pan,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: phoneController,
                  label: AppStrings.shopPhone,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: ShopValidators.phone,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: addressController,
                  label: AppStrings.shopAddress,
                  icon: Icons.place_outlined,
                  validator: ShopValidators.address,
                ),
                const SizedBox(height: 28),
                PrimaryButton(label: AppStrings.submit, loading: loading, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
