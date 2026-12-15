import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../models/shop_models.dart';

/// Starts empty until Astro Shop catalogue is loaded from backend.
class ShopNotifier extends Notifier<ShopState> {
  @override
  ShopState build() {
    return const ShopState(products: []);
  }

  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleWishlistFilter(bool wishlistOnly) {
    state = state.copyWith(wishlistOnly: wishlistOnly);
  }

  void toggleWishlist(String productId) {
    final next = Set<String>.from(state.wishlistIds);
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    state = state.copyWith(wishlistIds: next);
  }

  void addToCart(AstroProduct product) {
    final idx = state.cart.indexWhere((c) => c.product.id == product.id);
    final updated = List<CartItem>.from(state.cart);
    if (idx >= 0) {
      final item = updated[idx];
      updated[idx] = CartItem(product: product, quantity: item.quantity + 1);
    } else {
      updated.add(CartItem(product: product, quantity: 1));
    }
    state = state.copyWith(cart: updated);
  }

  void updateQuantity(String productId, int delta) {
    final updated = <CartItem>[];
    for (final item in state.cart) {
      if (item.product.id != productId) {
        updated.add(item);
      } else {
        final nextQty = item.quantity + delta;
        if (nextQty > 0) {
          updated.add(CartItem(product: item.product, quantity: nextQty));
        }
      }
    }
    state = state.copyWith(cart: updated);
  }

  bool placeOrder({required String paymentMethod}) {
    if (state.cart.isEmpty) return false;
    final total = state.cartTotal;

    if (paymentMethod == 'Astromett Wallet') {
      final paid = ref
          .read(walletProvider.notifier)
          .deduct(
            total,
            title: 'Astro Shop Order (${state.cartCount} items)',
            category: 'Astro Shop',
          );
      if (!paid) return false;
    }

    final order = AstroOrder(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      items: List<CartItem>.from(state.cart),
      totalInr: total,
      paymentMethod: paymentMethod,
      status: 'Certified & Preparing Dispatch',
      trackingStep: 1,
      placedAt: DateTime.now(),
    );

    state = state.copyWith(cart: const [], orders: [order, ...state.orders]);
    return true;
  }
}

final shopProvider = NotifierProvider<ShopNotifier, ShopState>(
  ShopNotifier.new,
);
