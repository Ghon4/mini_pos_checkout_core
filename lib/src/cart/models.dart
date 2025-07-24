import 'package:equatable/equatable.dart';
import '../catalog/item.dart';

/// Represents a line in the cart (an item, its quantity, and discount).
class CartLine extends Equatable {
  final Item item;
  final int qty;
  final double discount; // 0.0..1.0 (e.g. 0.15 for 15%)

  const CartLine({required this.item, required this.qty, this.discount = 0.0});

  double get lineNet => item.price * qty * (1 - discount);

  @override
  List<Object?> get props => [item, qty, discount];
}

/// Represents the running totals for the cart.
class CartTotals extends Equatable {
  final double subtotal;
  final double vat;
  final double grandTotal;

  const CartTotals({required this.subtotal, required this.vat, required this.grandTotal});

  @override
  List<Object?> get props => [subtotal, vat, grandTotal];
}

/// Represents the state of the cart (lines and totals).
class CartState extends Equatable {
  final List<CartLine> lines;
  final CartTotals totals;

  const CartState({required this.lines, required this.totals});

  factory CartState.empty() => CartState(
        lines: const [],
        totals: const CartTotals(subtotal: 0, vat: 0, grandTotal: 0),
      );

  @override
  List<Object?> get props => [lines, totals];
} 