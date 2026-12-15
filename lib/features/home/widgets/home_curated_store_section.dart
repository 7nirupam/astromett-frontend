import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/state_views.dart';
import '../../shop/models/shop_models.dart';
import 'home_tokens.dart';

/// "Curated for your chart" Store strip matching `astromett_home_dashboard.html`.
///
/// Renders square product tiles when `products` are available from the backend
/// and a clean, non-fabricated empty state when `products.isEmpty`.
class HomeCuratedStoreSection extends StatelessWidget {
  const HomeCuratedStoreSection({
    super.key,
    required this.tokens,
    required this.products,
  });

  final HomeTokens tokens;
  final List<AstroProduct> products;

  @override
  Widget build(BuildContext context) {
    final curated = products.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                'Curated for your chart',
                style: tokens.headlineMd(tokens.onSurface),
              ),
            ),
            TextButton(
              onPressed: () => context.go(RoutePaths.shop),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Browse Store',
                style: tokens.labelMd(tokens.secondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (curated.isEmpty)
          InlineEmptyStateCard(
            icon: Icons.storefront_outlined,
            title: 'No curated items yet.',
            subtitle:
                'Certified spiritual essentials matched to your chart will appear once the Astro Shop catalog syncs.',
            actionLabel: 'Browse Store',
            onAction: () => context.go(RoutePaths.shop),
            backgroundColor: tokens.softSurface,
            borderColor: tokens.outlineVariant,
            iconColor: tokens.secondary,
            titleColor: tokens.onSurface,
            subtitleColor: tokens.onSurfaceVariant,
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 920
                  ? 4
                  : (constraints.maxWidth >= 600 ? 3 : 2);
              const gap = 12.0;
              final cardWidth =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final product in curated)
                    SizedBox(
                      width: cardWidth,
                      child: _CuratedProductCard(
                        tokens: tokens,
                        product: product,
                        onTap: () => context.go(
                          RoutePaths.productDetailPath(product.id),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _CuratedProductCard extends StatelessWidget {
  const _CuratedProductCard({
    required this.tokens,
    required this.product,
    required this.onTap,
  });

  final HomeTokens tokens;
  final AstroProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HomeSurfaceCard(
      tokens: tokens,
      radius: 24,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ColoredBox(
              color: tokens.softSurface,
              child: product.imageUrl != null &&
                      product.imageUrl!.trim().isNotEmpty
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(
                          Icons.spa_outlined,
                          size: 32,
                          color: tokens.secondary,
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.spa_outlined,
                        size: 32,
                        color: tokens.secondary,
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.bodyMd(tokens.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.currencyInr(product.priceInr),
                  style: tokens.labelLg(tokens.primary, true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
