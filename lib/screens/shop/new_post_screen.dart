import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../models/post.dart';
import '../../models/shop.dart';
import '../../services/post_store.dart';
import '../../utils/size_recommender.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'garment_scan_screen.dart';

/// US-047: a shop posts a product with photos, sizes and price.
/// US-058: fabric and care details for the product page.
/// US-049: Scan garment adds real chest, length and sleeve measurements.
///
/// - Save draft keeps it private; Publish puts it in shoppers' feeds.
/// - Publish checks every required field first and highlights what's missing.
/// - Pass [existing] (and its [draft] flag) to edit a post; publishing again
///   replaces it, so shoppers see the change.
class NewPostScreen extends StatefulWidget {
  final Shop shop;
  final Post? existing;
  final bool draft;

  const NewPostScreen({super.key, required this.shop, this.existing, this.draft = false});

  @override
  State<NewPostScreen> createState() => _NewPostScreenState();
}

class _NewPostScreenState extends State<NewPostScreen> {
  static const List<String> allSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'Free size'];

  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final captionController = TextEditingController();
  final fabricController = TextEditingController();
  final careController = TextEditingController();
  Map<String, double> garmentCm = {};
  late final String id = widget.existing?.id ?? PostStore.instance.newId();

  Garment garment = Garment.top;
  // A Set, so ticking and checking a size is O(1).
  final Set<String> sizes = {};
  // Photos as stored (base64) and decoded once for showing, kept side by side
  // so the grid never decodes a photo again on rebuild.
  final List<String> photos = [];
  final List<Uint8List> previews = [];
  String? sizesError;
  String? photosError;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      titleController.text = p.title;
      priceController.text = '${p.priceNpr}';
      captionController.text = p.caption;
      fabricController.text = p.fabric;
      careController.text = p.care;
      garmentCm = Map.of(p.garmentCm);
      garment = p.garment;
      sizes.addAll(p.sizes);
      _loadPhotos(p);
    }
  }

  Future<void> _loadPhotos(Post p) async {
    final list = widget.draft
        ? (await PostStore.instance.loadDraft(p.id))?.$2 ?? const <String>[]
        : await PostStore.instance.photosOf(p.id);
    if (!mounted) return;
    setState(() {
      for (final text in list) {
        photos.add(text);
        previews.add(base64Decode(text));
      }
    });
  }

  /// Picks up to the photos still allowed. The picker shrinks them to 800 px
  /// at quality 60, so each one is small before we ever read it.
  Future<void> _addPhotos() async {
    final room = Post.maxPhotos - photos.length;
    if (room <= 0) return;
    final picker = ImagePicker();
    final List<XFile> files;
    if (room == 1) {
      final one = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 60);
      files = one == null ? const [] : [one];
    } else {
      files = await picker.pickMultiImage(maxWidth: 800, imageQuality: 60, limit: room);
    }
    var tooBig = false;
    for (final f in files.take(room)) {
      final bytes = await f.readAsBytes();
      final text = PostStore.instance.encodePhoto(bytes);
      if (text == null) {
        tooBig = true;
        continue;
      }
      photos.add(text);
      previews.add(bytes);
    }
    if (!mounted) return;
    setState(() => photosError = null);
    if (tooBig) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.photoTooBig)));
    }
  }

  void _removePhoto(int i) => setState(() {
        photos.removeAt(i);
        previews.removeAt(i);
      });

  Post _post() => Post(
        id: id,
        shopId: widget.shop.id,
        shopName: widget.shop.name,
        title: titleController.text.trim(),
        garment: garment,
        priceNpr: int.tryParse(priceController.text.trim()) ?? 0,
        // Keep the size order of allSizes, so every post lists them the same way.
        sizes: [for (final s in allSizes) if (sizes.contains(s)) s],
        caption: captionController.text.trim(),
        fabric: fabricController.text.trim(),
        care: careController.text.trim(),
        stock: widget.existing?.stock ?? const {},
        garmentCm: garmentCm,
        likes: widget.existing?.likes ?? 0,
        comments: widget.existing?.comments ?? 0,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
      );

  /// AC1: a draft can be saved half-finished. Shoppers don't see it.
  void _saveDraft() {
    PostStore.instance.saveDraft(_post(), photos);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.draftSaved)));
    Navigator.of(context).pop(true);
  }

  /// AC2: every required field is checked and highlighted before publishing.
  void _publish() {
    final fieldsOk = formKey.currentState!.validate();
    setState(() {
      sizesError = sizes.isEmpty ? AppStrings.pickASize : null;
      photosError = photos.isEmpty ? AppStrings.addAPhoto : null;
    });
    if (!fieldsOk || sizesError != null || photosError != null) return;
    setState(() => loading = true);
    PostStore.instance.publish(_post(), photos, isNew: widget.existing == null || widget.draft);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.postPublished)));
    Navigator.of(context).pop(true);
  }

  /// US-049: measure the garment on the floor next to an A4 sheet.
  Future<void> _scanGarment() async {
    final result = await Navigator.of(context)
        .push<Map<String, double>>(MaterialPageRoute(builder: (_) => const GarmentScanScreen()));
    if (result != null && mounted) setState(() => garmentCm = result);
  }

  @override
  void dispose() {
    titleController.dispose();
    priceController.dispose();
    captionController.dispose();
    fabricController.dispose();
    careController.dispose();
    super.dispose();
  }

  String _garmentLabel(Garment g) {
    switch (g) {
      case Garment.top:
        return AppStrings.categoryTop;
      case Garment.jeans:
        return AppStrings.categoryJeans;
      case Garment.dress:
        return AppStrings.categoryDress;
    }
  }

  Widget _label(String text, {String? error}) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Row(
          children: [
            Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
            if (error != null) ...[
              const SizedBox(width: 10),
              Expanded(child: Text(error, style: TextStyle(color: AppColors.error, fontSize: 13))),
            ],
          ],
        ),
      );

  Widget _photoGrid() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < previews.length; i++)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                // cacheWidth: decode at thumbnail size, not the full photo.
                child: Image.memory(previews[i], width: 90, height: 110, fit: BoxFit.cover, cacheWidth: 270),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: InkWell(
                  onTap: () => _removePhoto(i),
                  child: const CircleAvatar(radius: 12, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        if (photos.length < Post.maxPhotos)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _addPhotos,
            child: Container(
              width: 90,
              height: 110,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: photosError == null ? AppColors.border : AppColors.error, width: 1.5),
                color: AppColors.card,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, color: AppColors.blue),
                  const SizedBox(height: 6),
                  Text(AppStrings.addPhotos, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? AppStrings.newPost : AppStrings.editPost)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label('${AppStrings.photos} · ${AppStrings.photosLimit(Post.maxPhotos)}', error: photosError),
                _photoGrid(),
                const SizedBox(height: 18),
                AppTextField(
                  controller: titleController,
                  label: AppStrings.itemName,
                  icon: Icons.checkroom_outlined,
                  validator: (v) => (v ?? '').trim().isEmpty ? AppStrings.enterItemName : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: priceController,
                  label: AppStrings.priceNpr,
                  icon: Icons.sell_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) => (int.tryParse((v ?? '').trim()) ?? 0) <= 0 ? AppStrings.enterPrice : null,
                ),
                _label(AppStrings.category),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final g in Garment.values)
                      ChoiceChip(
                        label: Text(_garmentLabel(g)),
                        selected: garment == g,
                        onSelected: (_) => setState(() => garment = g),
                      ),
                  ],
                ),
                _label(AppStrings.sizesAvailable, error: sizesError),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in allSizes)
                      FilterChip(
                        label: Text(s),
                        selected: sizes.contains(s),
                        onSelected: (on) => setState(() {
                          on ? sizes.add(s) : sizes.remove(s);
                          if (sizes.isNotEmpty) sizesError = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: captionController,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: InputDecoration(
                    labelText: AppStrings.caption,
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 4),
                AppTextField(controller: fabricController, label: AppStrings.fabric, icon: Icons.texture),
                const SizedBox(height: 14),
                AppTextField(controller: careController, label: AppStrings.care, icon: Icons.local_laundry_service_outlined),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _scanGarment,
                  icon: const Icon(Icons.straighten),
                  label: Text(garmentCm.isEmpty
                      ? AppStrings.scanGarment
                      : [for (final e in garmentCm.entries) '${AppStrings.garmentPartName(e.key)} ${e.value.toStringAsFixed(1)}']
                          .join(' · ')),
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: AppStrings.publish, loading: loading, onPressed: _publish),
                const SizedBox(height: 10),
                PrimaryButton(label: AppStrings.saveDraft, outlined: true, onPressed: loading ? null : _saveDraft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
