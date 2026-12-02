import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}

typedef CartState = Map<String, CartItem>;

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => {};

  void addItem(Product product) {
    addItemWithQuantity(product, 1);
  }

  void addItemWithQuantity(Product product, int qty) {
    if (qty <= 0) return;
    if (state.containsKey(product.id)) {
      state = {
        ...state,
        product.id: state[product.id]!.copyWith(
          quantity: state[product.id]!.quantity + qty,
        ),
      };
    } else {
      state = {
        ...state,
        product.id: CartItem(product: product, quantity: qty),
      };
    }
  }

  void removeSingleItem(String productId) {
    if (!state.containsKey(productId)) return;

    if (state[productId]!.quantity > 1) {
      state = {
        ...state,
        productId: state[productId]!.copyWith(
          quantity: state[productId]!.quantity - 1,
        ),
      };
    } else {
      final updated = CartState.from(state);
      updated.remove(productId);
      state = updated;
    }
  }

  void clearCart() {
    state = {};
  }

  int get totalItems =>
      state.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => state.values
      .fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
}

final cartProvider =
    NotifierProvider<CartNotifier, CartState>(CartNotifier.new);
