class AstroProduct {
  const AstroProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.priceInr,
    required this.description,
    required this.astrologicalBenefit,
    required this.isCertified,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String category;
  final double priceInr;
  final String description;
  final String astrologicalBenefit;
  final bool isCertified;
  final String? imageUrl;
}

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final AstroProduct product;
  final int quantity;

  double get subtotal => product.priceInr * quantity;
}

class AstroOrder {
  const AstroOrder({
    required this.id,
    required this.items,
    required this.totalInr,
    required this.paymentMethod,
    required this.status,
    required this.trackingStep,
    required this.placedAt,
  });

  final String id;
  final List<CartItem> items;
  final double totalInr;
  final String paymentMethod;
  final String status;
  final int
  trackingStep; // 0: Placed, 1: Certified & Packed, 2: Shipped, 3: Delivered
  final DateTime placedAt;
}

class ShopState {
  const ShopState({
    required this.products,
    this.cart = const [],
    this.orders = const [],
    this.wishlistIds = const {},
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.wishlistOnly = false,
  });

  final List<AstroProduct> products;
  final List<CartItem> cart;
  final List<AstroOrder> orders;
  final Set<String> wishlistIds;
  final String selectedCategory;
  final String searchQuery;
  final bool wishlistOnly;

  double get cartTotal => cart.fold<double>(0, (s, item) => s + item.subtotal);
  int get cartCount => cart.fold<int>(0, (s, item) => s + item.quantity);

  ShopState copyWith({
    List<CartItem>? cart,
    List<AstroOrder>? orders,
    Set<String>? wishlistIds,
    String? selectedCategory,
    String? searchQuery,
    bool? wishlistOnly,
  }) {
    return ShopState(
      products: products,
      cart: cart ?? this.cart,
      orders: orders ?? this.orders,
      wishlistIds: wishlistIds ?? this.wishlistIds,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      wishlistOnly: wishlistOnly ?? this.wishlistOnly,
    );
  }
}
