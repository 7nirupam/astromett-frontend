import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../services/demo_profile_fixture.dart';
import '../../../shared/widgets/editorial_header.dart';
import '../../../shared/widgets/editorial_tokens.dart';
import '../../../shared/widgets/editorial_top_utility_bar.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../profile/providers/profile_photos_provider.dart';
import '../../rewards/providers/rewards_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../providers/shop_provider.dart';

/// Astro Shop catalogue harmonized strictly with the Astromett Home
/// visual design system (`EditorialTokens`, `#FAF8FD` / `#14111D`,
/// crisp `#FFFFFF` cards with `1px outlineVariant`, Playfair headings,
/// purple primary CTA buttons & shared `EditorialTopUtilityStrip`).
class ShopProductsScreen extends ConsumerStatefulWidget {
  const ShopProductsScreen({super.key});

  @override
  ConsumerState<ShopProductsScreen> createState() => _ShopProductsScreenState();
}

class _ShopProductsScreenState extends ConsumerState<ShopProductsScreen> {
  static const _categories = [
    'All',
    'Gemstones',
    'Rudraksha',
    'Yantras',
    'Books',
  ];

  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(shopProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final screen = Responsive.of(context);
    final isMobile = screen == ScreenSize.mobile;
    final isTablet = screen == ScreenSize.tablet;
    final isDesktop = screen == ScreenSize.desktop;

    final shop = ref.watch(shopProvider);
    final auth = ref.watch(authProvider);
    final user = auth.currentUser ?? DemoProfileFixture.demoUser;
    ref.watch(profilePhotosProvider);
    final primaryPhoto = ref.read(profilePhotosProvider.notifier).primaryPhoto;
    final wallet = ref.watch(walletProvider);
    final rewards = ref.watch(rewardsProvider);
    final notifications = ref.watch(notificationsProvider);

    final q = shop.searchQuery.toLowerCase();
    final items = shop.products.where((p) {
      if (shop.selectedCategory != 'All' &&
          p.category != shop.selectedCategory) {
        return false;
      }
      if (shop.wishlistOnly && !shop.wishlistIds.contains(p.id)) {
        return false;
      }
      if (q.isNotEmpty &&
          !p.name.toLowerCase().contains(q) &&
          !p.category.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();

    final horizontalPad = isMobile ? 16.0 : (isDesktop ? 32.0 : 24.0);
    final verticalPad = isMobile ? 20.0 : 24.0;

    final quickControls = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _ShopOutlineActionPill(
          tokens: t,
          icon: Icons.inventory_2_outlined,
          label: 'Orders',
          onTap: () => context.push(RoutePaths.orders),
        ),
        _ShopOutlineActionPill(
          tokens: t,
          icon: shop.wishlistOnly
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          label: 'Wishlist (${shop.wishlistIds.length})',
          active: shop.wishlistOnly,
          onTap: () => ref
              .read(shopProvider.notifier)
              .toggleWishlistFilter(!shop.wishlistOnly),
        ),
        _ShopOutlineActionPill(
          tokens: t,
          icon: Icons.shopping_bag_outlined,
          label: shop.cartCount > 0 ? 'Cart (${shop.cartCount})' : 'Cart',
          onTap: () => context.push(RoutePaths.cart),
        ),
      ],
    );

    final bodyContent = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        verticalPad,
        horizontalPad,
        isMobile ? 28.0 : 40.0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 1120 : 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isMobile) ...[
                Text('Astro Shop', style: t.headlineLg(t.onSurface)),
                const SizedBox(height: 4),
                Text(
                  'Gemstones, rudraksha, yantras and astrology books',
                  style: t.bodySm(t.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                quickControls,
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Curated spiritual essentials',
                            style: t.bodySm(t.onSurfaceVariant),
                          ),
                          const SizedBox(height: 2),
                          Text('Astro Shop', style: t.headlineLg(t.onSurface)),
                          const SizedBox(height: 2),
                          Text(
                            'Gemstones, rudraksha, yantras and astrology books',
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    EditorialTopUtilityStrip(
                      tokens: t,
                      rewardPointsOverride: rewards.points,
                      cashBalanceOverride: wallet.cashBalance,
                      cartCountOverride: shop.cartCount,
                      unreadNotificationsOverride: notifications.unreadCount,
                      userInitialsOverride: user.initials,
                      avatarBytesOverride: primaryPhoto?.bytes,
                      userNameOverride: user.fullName,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                quickControls,
              ],
              const SizedBox(height: 18),
              Material(
                color: t.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: t.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 14, right: 8),
                      child: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: t.onSurfaceVariant,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) =>
                            ref.read(shopProvider.notifier).setSearchQuery(v),
                        style: t.bodyMd(t.onSurface),
                        decoration: InputDecoration(
                          hintText:
                              'Search gemstones, rudraksha, yantras or books...',
                          hintStyle: t.bodyMd(t.onSurfaceVariant),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          ref.read(shopProvider.notifier).setSearchQuery('');
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: t.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final cat in _categories) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Material(
                          color: shop.selectedCategory == cat
                              ? t.primary
                              : t.surface,
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: shop.selectedCategory == cat
                                  ? t.primary
                                  : t.outlineVariant,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => ref
                                .read(shopProvider.notifier)
                                .selectCategory(cat),
                            hoverColor: t.softSurface,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Text(
                                cat,
                                style: t.labelMd(
                                  shop.selectedCategory == cat
                                      ? t.onPrimary
                                      : t.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              EditorialSurfaceCard(
                tokens: t,
                radius: 16,
                backgroundColor: t.softSurface,
                hasShadow: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 17,
                      color: t.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Certified quality: every gemstone and sacred item includes lab & Vedic authenticity verification.',
                        style: t.bodySm(t.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (items.isEmpty)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      backgroundColor: t.softSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 34,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: t.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.storefront_outlined,
                              size: 24,
                              color: t.secondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            shop.products.isEmpty
                                ? 'Astro Shop products will appear here.'
                                : 'No matching products',
                            textAlign: TextAlign.center,
                            style: t.headlineSm(t.onSurface),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            shop.products.isEmpty
                                ? 'Certified gemstones, rudraksha, and yantras will load once connected to the backend.'
                                : 'Adjust your search or wishlist filter to see available items.',
                            textAlign: TextAlign.center,
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = isDesktop ? 4 : (isTablet ? 2 : 1);
                    const gap = 16.0;
                    final cardWidth =
                        (constraints.maxWidth - (cols - 1) * gap) / cols;

                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final p in items)
                          SizedBox(
                            width: cardWidth,
                            child: EditorialSurfaceCard(
                              tokens: t,
                              radius: 24,
                              padding: const EdgeInsets.all(14),
                              onTap: () => context.push(
                                RoutePaths.productDetailPath(p.id),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (p.isCertified)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.primaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            'Certified',
                                            style: t.labelSm(t.primary),
                                          ),
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      Material(
                                        color: t.softSurface,
                                        shape: CircleBorder(
                                          side: BorderSide(
                                            color: t.outlineVariant,
                                          ),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: InkWell(
                                          onTap: () => ref
                                              .read(shopProvider.notifier)
                                              .toggleWishlist(p.id),
                                          customBorder: const CircleBorder(),
                                          child: SizedBox(
                                            width: 32,
                                            height: 32,
                                            child: Icon(
                                              shop.wishlistIds.contains(p.id)
                                                  ? Icons.favorite_rounded
                                                  : Icons
                                                        .favorite_border_rounded,
                                              size: 16,
                                              color:
                                                  shop.wishlistIds.contains(
                                                    p.id,
                                                  )
                                                  ? t.romanticAccent
                                                  : t.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  AspectRatio(
                                    aspectRatio: 1,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: t.softSurface,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.diamond_outlined,
                                        size: 34,
                                        color: t.secondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.titleMd(t.onSurface),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    Formatters.currencyInr(p.priceInr),
                                    style: t.monoMd(t.primary),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: () {
                                      ref
                                          .read(shopProvider.notifier)
                                          .addToCart(p);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${p.name} added to cart.',
                                              ),
                                            ),
                                          );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: t.primary,
                                      foregroundColor: t.onPrimary,
                                      shape: const StadiumBorder(),
                                      minimumSize: const Size.fromHeight(38),
                                      elevation: 0,
                                    ),
                                    child: const Text('Add to cart'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );

    return ColoredBox(
      color: t.background,
      child: isMobile
          ? Column(
              children: [
                EditorialBrandTopBar(
                  tokens: t,
                  cashBalance: wallet.cashBalance,
                  cartCount: shop.cartCount,
                  userInitials: user.initials,
                  avatarBytes: primaryPhoto?.bytes,
                ),
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
    );
  }
}

class _ShopOutlineActionPill extends StatelessWidget {
  const _ShopOutlineActionPill({
    required this.tokens,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: active ? tokens.primaryContainer : tokens.surface,
        foregroundColor: active ? tokens.primary : tokens.onSurface,
        side: BorderSide(
          color: active ? tokens.primary : tokens.outlineVariant,
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      ),
      icon: Icon(
        icon,
        size: 16,
        color: active ? tokens.primary : tokens.secondary,
      ),
      label: Text(label, style: tokens.labelMd()),
    );
  }
}

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedView = 0;
  int _quantity = 1;
  final _pincodeController = TextEditingController();
  String? _pincodeStatus;

  static const _views = [
    (label: 'Studio', icon: Icons.diamond_outlined),
    (label: 'Close-up', icon: Icons.zoom_in_rounded),
    (label: 'Lab Cert', icon: Icons.verified_outlined),
    (label: 'Package', icon: Icons.inventory_2_outlined),
  ];

  @override
  void dispose() {
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final shop = ref.watch(shopProvider);
    final isDesktop = Responsive.isDesktop(context);
    final matches = shop.products
        .where((p) => p.id == widget.productId)
        .toList();

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.shop);
      }
    }

    if (matches.isEmpty) {
      return ColoredBox(
        color: t.background,
        child: Column(
          children: [
            EditorialContextualHeader(
              tokens: t,
              backTooltip: 'Back to Astro Shop',
              onBack: goBack,
              title: 'Product',
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: EditorialSurfaceCard(
                      tokens: t,
                      radius: 24,
                      backgroundColor: t.softSurface,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.diamond_outlined,
                            size: 32,
                            color: t.secondary,
                          ),
                          const SizedBox(height: 12),
                          Text('Product not found.', style: t.headlineSm()),
                          const SizedBox(height: 6),
                          Text(
                            'This item may have been removed or is not yet loaded from the catalogue.',
                            textAlign: TextAlign.center,
                            style: t.bodyMd(t.onSurfaceVariant),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: goBack,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: t.primary,
                              foregroundColor: t.onPrimary,
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            child: const Text('Back to Astro Shop'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final p = matches.first;
    final wished = shop.wishlistIds.contains(p.id);

    final galleryPane = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 5 / 4,
            child: Container(
              decoration: BoxDecoration(
                color: t.softSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: t.outlineVariant),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _views[_selectedView].icon,
                      size: 54,
                      color: t.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${p.name} · ${_views[_selectedView].label}',
                      style: t.bodySm(t.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < _views.length; i++) ...[
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedView = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: i == _selectedView
                            ? t.primaryContainer
                            : t.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: i == _selectedView
                              ? t.primary
                              : t.outlineVariant,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _views[i].icon,
                            size: 18,
                            color: i == _selectedView
                                ? t.primary
                                : t.onSurfaceVariant,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _views[i].label,
                            style: t.labelSm(
                              i == _selectedView
                                  ? t.primary
                                  : t.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (i < _views.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );

    final detailsPane = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: t.softSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Text(p.category, style: t.labelMd(t.onSurface)),
              ),
              if (p.isCertified)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: t.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 14,
                        color: t.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Lab & Vedic Certified',
                        style: t.labelMd(t.primary),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(p.name, style: t.headlineMd(t.onSurface)),
          const SizedBox(height: 6),
          Text(
            Formatters.currencyInr(p.priceInr),
            style: t.headlineLg(t.primary),
          ),
          const SizedBox(height: 12),
          Text(p.description, style: t.bodyLg(t.onSurfaceVariant)),
          const SizedBox(height: 18),
          Row(
            children: [
              Text('Quantity', style: t.titleMd(t.onSurface)),
              const SizedBox(width: 14),
              Container(
                decoration: BoxDecoration(
                  color: t.softSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: t.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove_rounded, size: 17),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text('$_quantity', style: t.monoMd(t.onSurface)),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _quantity++),
                      icon: const Icon(Icons.add_rounded, size: 17),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    for (var i = 0; i < _quantity; i++) {
                      ref.read(shopProvider.notifier).addToCart(p);
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${p.name} added to cart.')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: t.softSurface,
                    foregroundColor: t.primary,
                    side: BorderSide(color: t.outlineVariant),
                    minimumSize: const Size.fromHeight(44),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Add to Cart'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    for (var i = 0; i < _quantity; i++) {
                      ref.read(shopProvider.notifier).addToCart(p);
                    }
                    context.push(RoutePaths.cart);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.primary,
                    foregroundColor: t.onPrimary,
                    minimumSize: const Size.fromHeight(44),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text('Buy Now'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: t.outlineVariant),
          const SizedBox(height: 14),
          Text('Check Delivery Availability', style: t.titleMd(t.onSurface)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '6-digit Pincode',
                    filled: true,
                    fillColor: t.softSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: t.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: t.outlineVariant),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  final pin = _pincodeController.text.trim();
                  setState(() {
                    _pincodeStatus = RegExp(r'^\d{6}$').hasMatch(pin)
                        ? 'Insured delivery available to $pin in 3–5 business days.'
                        : 'Enter a valid 6-digit Indian pincode.';
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: t.primary,
                  side: BorderSide(color: t.outlineVariant),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                child: const Text('Check'),
              ),
            ],
          ),
          if (_pincodeStatus != null) ...[
            const SizedBox(height: 8),
            Text(
              _pincodeStatus!,
              style: t.bodySm(
                _pincodeStatus!.startsWith('Insured')
                    ? const Color(0xFF15803D)
                    : t.error,
              ),
            ),
          ],
          const SizedBox(height: 10),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Astrological Purpose & Benefits',
              style: t.titleMd(t.onSurface),
            ),
            initiallyExpanded: true,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    p.astrologicalBenefit,
                    style: t.bodyMd(t.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Authenticity & Lab Certification',
              style: t.titleMd(t.onSurface),
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Accompanied by lab verification certificate and pre-dispatch Vedic quality check.',
                    style: t.bodyMd(t.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Astro Shop',
            onBack: goBack,
            title: p.name,
            trailing: IconButton(
              onPressed: () =>
                  ref.read(shopProvider.notifier).toggleWishlist(p.id),
              icon: Icon(
                wished
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: wished ? t.romanticAccent : t.onSurface,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: galleryPane),
                            const SizedBox(width: 20),
                            Expanded(flex: 7, child: detailsPane),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            galleryPane,
                            const SizedBox(height: 16),
                            detailsPane,
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final shop = ref.watch(shopProvider);
    final isDesktop = Responsive.isDesktop(context);
    final wishlistedProducts = shop.products
        .where((p) => shop.wishlistIds.contains(p.id))
        .toList();

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.shop);
      }
    }

    final summaryCard = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order Summary', style: t.headlineSm(t.onSurface)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Items (${shop.cartCount})', style: t.bodyMd(t.onSurface)),
              Text(
                Formatters.currencyInr(shop.cartTotal),
                style: t.monoMd(t.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Certified Packaging', style: t.bodyMd(t.onSurfaceVariant)),
              Text(
                'Complimentary',
                style: t.labelMd(const Color(0xFF15803D)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: t.outlineVariant),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: t.titleMd(t.onSurface)),
              Text(
                Formatters.currencyInr(shop.cartTotal),
                style: t.headlineSm(t.primary),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => context.push(RoutePaths.checkout),
            style: ElevatedButton.styleFrom(
              backgroundColor: t.primary,
              foregroundColor: t.onPrimary,
              minimumSize: const Size.fromHeight(46),
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: const Text('Proceed to Checkout'),
          ),
        ],
      ),
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Astro Shop',
            onBack: goBack,
            title: 'Cart & Wishlist',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${shop.cartCount} item(s) in cart · ${wishlistedProducts.length} saved',
                        style: t.bodyMd(t.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: t.softSurface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: t.outlineVariant),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _CartTabPill(
                                tokens: t,
                                label: 'Cart (${shop.cartCount})',
                                selected: _selectedTab == 0,
                                onTap: () => setState(() => _selectedTab = 0),
                              ),
                              const SizedBox(width: 4),
                              _CartTabPill(
                                tokens: t,
                                label:
                                    'Wishlist (${wishlistedProducts.length})',
                                selected: _selectedTab == 1,
                                onTap: () => setState(() => _selectedTab = 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_selectedTab == 1)
                        wishlistedProducts.isEmpty
                            ? _ShopEmptyCard(
                                tokens: t,
                                icon: Icons.favorite_border_rounded,
                                title: 'Your wishlist is empty',
                                subtitle:
                                    'Save gemstones, yantras, or sacred items here for later review.',
                                actionLabel: 'Browse Shop',
                                onAction: goBack,
                              )
                            : Column(
                                children: [
                                  for (final p in wishlistedProducts) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: EditorialSurfaceCard(
                                        tokens: t,
                                        radius: 20,
                                        padding: const EdgeInsets.all(14),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    p.name,
                                                    style: t.titleMd(
                                                      t.onSurface,
                                                    ),
                                                  ),
                                                  Text(
                                                    Formatters.currencyInr(
                                                      p.priceInr,
                                                    ),
                                                    style: t.monoMd(t.primary),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () {
                                                ref
                                                    .read(shopProvider.notifier)
                                                    .addToCart(p);
                                                setState(
                                                  () => _selectedTab = 0,
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: t.primary,
                                                foregroundColor: t.onPrimary,
                                                shape: const StadiumBorder(),
                                                elevation: 0,
                                              ),
                                              child: const Text('Move to Cart'),
                                            ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              onPressed: () => ref
                                                  .read(shopProvider.notifier)
                                                  .toggleWishlist(p.id),
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: t.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                      else if (shop.cart.isEmpty)
                        _ShopEmptyCard(
                          tokens: t,
                          icon: Icons.shopping_bag_outlined,
                          title: 'Your cart is empty',
                          subtitle:
                              'Explore certified gemstones, yantras, and sacred items.',
                          actionLabel: 'Browse Shop',
                          onAction: goBack,
                        )
                      else if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 8,
                              child: Column(
                                children: [
                                  for (final item in shop.cart)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: _CartItemTile(
                                        tokens: t,
                                        item: item,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(flex: 4, child: summaryCard),
                          ],
                        )
                      else ...[
                        for (final item in shop.cart)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _CartItemTile(tokens: t, item: item),
                          ),
                        const SizedBox(height: 12),
                        summaryCard,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTabPill extends StatelessWidget {
  const _CartTabPill({
    required this.tokens,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final EditorialTokens tokens;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.primary : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: tokens.labelMd(
              selected ? tokens.onPrimary : tokens.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  const _CartItemTile({required this.tokens, required this.item});

  final EditorialTokens tokens;
  final dynamic item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EditorialSurfaceCard(
      tokens: tokens,
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name as String,
                  style: tokens.titleMd(tokens.onSurface),
                ),
                Text(
                  Formatters.currencyInr(item.subtotal as double),
                  style: tokens.monoMd(tokens.primary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => ref
                .read(shopProvider.notifier)
                .updateQuantity(item.product.id as String, -1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${item.quantity}', style: tokens.monoMd(tokens.onSurface)),
          IconButton(
            onPressed: () => ref
                .read(shopProvider.notifier)
                .updateQuantity(item.product.id as String, 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  String _paymentMethod = 'Astromett Wallet';

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = EditorialTokens.of(context);
    final shop = ref.watch(shopProvider);
    final wallet = ref.watch(walletProvider);
    final isDesktop = Responsive.isDesktop(context);

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.cart);
      }
    }

    final checkoutForm = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CheckoutStepBadge(
                tokens: t,
                icon: Icons.location_on_outlined,
                label: '1. Address',
              ),
              _CheckoutStepBadge(
                tokens: t,
                icon: Icons.payment_outlined,
                label: '2. Payment',
              ),
              _CheckoutStepBadge(
                tokens: t,
                icon: Icons.verified_outlined,
                label: '3. Confirm',
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Delivery Address',
              filled: true,
              fillColor: t.softSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.outlineVariant),
              ),
            ),
            validator: (v) =>
                Validators.requiredField(v, label: 'Delivery address'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _paymentMethod,
            dropdownColor: t.surface,
            decoration: InputDecoration(
              labelText: 'Payment Method',
              filled: true,
              fillColor: t.softSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.outlineVariant),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Astromett Wallet',
                child: Text('Astromett Wallet (Cash balance)'),
              ),
              DropdownMenuItem(value: 'UPI', child: Text('UPI')),
              DropdownMenuItem(value: 'Card', child: Text('Card')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _paymentMethod = v);
            },
          ),
          const SizedBox(height: 16),
          EditorialSurfaceCard(
            tokens: t,
            radius: 16,
            backgroundColor: t.softSurface,
            hasShadow: false,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cash balance: ${Formatters.currencyInr(wallet.cashBalance)}',
                  style: t.monoMd(t.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Promotional rewards (${Formatters.currencyInr(wallet.promotionalBalance)}) are tracked separately from cash balance.',
                  style: t.bodySm(t.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final summaryCard = EditorialSurfaceCard(
      tokens: t,
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order Summary', style: t.headlineSm(t.onSurface)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order Total', style: t.bodyMd(t.onSurfaceVariant)),
              Text(
                Formatters.currencyInr(shop.cartTotal),
                style: t.headlineSm(t.primary),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              final ok = ref
                  .read(shopProvider.notifier)
                  .placeOrder(paymentMethod: _paymentMethod);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Insufficient Astromett Wallet balance. Add money or switch payment method.',
                    ),
                  ),
                );
                return;
              }
              context.pushReplacement(RoutePaths.orders);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: t.primary,
              foregroundColor: t.onPrimary,
              minimumSize: const Size.fromHeight(46),
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: const Text('Place Order'),
          ),
        ],
      ),
    );

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Cart',
            onBack: goBack,
            title: 'Checkout',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1020),
                  child: Form(
                    key: _formKey,
                    child: isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 8, child: checkoutForm),
                              const SizedBox(width: 20),
                              Expanded(flex: 4, child: summaryCard),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              checkoutForm,
                              const SizedBox(height: 16),
                              summaryCard,
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutStepBadge extends StatelessWidget {
  const _CheckoutStepBadge({
    required this.tokens,
    required this.icon,
    required this.label,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tokens.primary),
          const SizedBox(width: 5),
          Text(label, style: tokens.labelSm(tokens.primary)),
        ],
      ),
    );
  }
}

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  static const _steps = [
    'Placed',
    'Certified',
    'Packed',
    'In Transit',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = EditorialTokens.of(context);
    final orders = ref.watch(shopProvider).orders;

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.shop);
      }
    }

    return ColoredBox(
      color: t.background,
      child: Column(
        children: [
          EditorialContextualHeader(
            tokens: t,
            backTooltip: 'Back to Astro Shop',
            onBack: goBack,
            title: 'Orders & Tracking',
            trailing: TextButton(
              onPressed: () => context.go(RoutePaths.transactions),
              child: Text('Wallet Txns', style: t.labelMd(t.secondary)),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: orders.isEmpty
                      ? _ShopEmptyCard(
                          tokens: t,
                          icon: Icons.inventory_2_outlined,
                          title: 'No orders placed yet',
                          subtitle:
                              'Your certified Astro Shop orders will appear here.',
                          actionLabel: 'Browse Shop',
                          onAction: goBack,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final o in orders)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: EditorialSurfaceCard(
                                  tokens: t,
                                  radius: 24,
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            o.id,
                                            style: t.monoMd(t.onSurface),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFDCFCE7),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              o.status,
                                              style: t.labelSm(
                                                const Color(0xFF14532D),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${o.items.length} item(s) · ${Formatters.currencyInr(o.totalInr)} via ${o.paymentMethod}',
                                        style: t.bodyMd(t.onSurfaceVariant),
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: _steps.asMap().entries.map((
                                          entry,
                                        ) {
                                          final done =
                                              entry.key <= o.trackingStep;
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: done
                                                  ? t.primaryContainer
                                                  : t.softSurface,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: t.outlineVariant,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  done
                                                      ? Icons
                                                            .check_circle_rounded
                                                      : Icons
                                                            .radio_button_unchecked_rounded,
                                                  size: 14,
                                                  color: done
                                                      ? t.primary
                                                      : t.onSurfaceVariant,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  entry.value,
                                                  style: t.labelSm(
                                                    done
                                                        ? t.primary
                                                        : t.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopEmptyCard extends StatelessWidget {
  const _ShopEmptyCard({
    required this.tokens,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final EditorialTokens tokens;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: EditorialSurfaceCard(
          tokens: tokens,
          radius: 24,
          backgroundColor: tokens.softSurface,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tokens.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 24, color: tokens.secondary),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.headlineSm(tokens.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: tokens.bodyMd(tokens.onSurfaceVariant),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    foregroundColor: tokens.onPrimary,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
