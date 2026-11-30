import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/promos.dart';
import '../services/auth_service.dart';
import '../services/home_repository.dart';
import '../widgets/product_card.dart';
import 'product_screen.dart';

/// US-025: what a banner slide opens: the products in that offer or
/// collection, each with the user's recommended size.
class CollectionScreen extends StatefulWidget {
  final Promo promo;

  const CollectionScreen({super.key, required this.promo});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  HomeData? data;

  @override
  void initState() {
    super.initState();
    HomeRepository.load(AuthService.instance.currentUser?.email ?? '').then((d) {
      if (mounted) setState(() => data = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = [
      for (final id in widget.promo.productIds)
        if (Catalog.byId(id) != null) Catalog.byId(id)!,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.promo.title())),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: ProductCard.width + 20,
          mainAxisExtent: 250,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemBuilder: (context, i) {
          final p = products[i];
          return ProductCard(
            product: p,
            recommendedSize: data?.sizeForProduct(p),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(product: p))),
          );
        },
      ),
    );
  }
}
