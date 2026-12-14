import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../services/post_store.dart';

/// US-050: the shop sets how many pieces are left in each size (AC1).
/// A size at 0 shows as sold out to shoppers (AC2), and the workspace warns
/// about sizes under [lowStock] (AC3). Saving writes at once, and product
/// pages read fresh, so shoppers see it straight away (AC4).
class StockScreen extends StatefulWidget {
  static const int lowStock = 3;

  final Post post;

  const StockScreen({super.key, required this.post});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  late final Map<String, TextEditingController> fields = {
    for (final s in widget.post.sizes) s: TextEditingController(text: '${widget.post.stock[s] ?? ''}'),
  };

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final stock = {for (final e in fields.entries) e.key: int.tryParse(e.value.text.trim()) ?? 0};
    PostStore.instance.setStock(widget.post, stock);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.stockSaved)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.stock)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(widget.post.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 6),
          Text(AppStrings.stockHelp, style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          for (final e in fields.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                  Expanded(
                    child: TextField(
                      controller: e.value,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                      decoration: InputDecoration(
                        labelText: AppStrings.piecesLeft,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: Text(AppStrings.save)),
        ],
      ),
    );
  }
}
