import 'package:equatable/equatable.dart';
import '../catalog/item.dart';

/// Represents a line in the cart (an item, its quantity, and discount).
class CartLine extends Equatable {
  const CartLine({required this.item, required this.qty, this.discount = 0.0});
  final Item item;
  final int qty;
  final double discount; // 0.0..1.0 (e.g. 0.15 for 15%)

  double get lineNet => item.price * qty * (1 - discount);

  @override
  List<Object?> get props => <Object?>[item, qty, discount];
}

/// Represents the running totals for the cart.
class CartTotals extends Equatable {
  const CartTotals({required this.subtotal, required this.vat, required this.grandTotal});
  final double subtotal;
  final double vat;
  final double grandTotal;

  @override
  List<Object?> get props => <Object?>[subtotal, vat, grandTotal];
}

/// Represents the state of the cart (lines and totals).
class CartState extends Equatable {
  const CartState({required this.lines, required this.totals});

  factory CartState.empty() => const CartState(
        lines: <CartLine>[],
        totals: CartTotals(subtotal: 0, vat: 0, grandTotal: 0),
      );
  final List<CartLine> lines;
  final CartTotals totals;

  @override
  List<Object?> get props => <Object?>[lines, totals];
} 