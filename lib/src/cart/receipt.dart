import 'package:equatable/equatable.dart';
import 'models.dart';

/// Represents a receipt for a completed checkout.
class Receipt extends Equatable {
  const Receipt({required this.header, required this.lines, required this.totals});
  final DateTime header;
  final List<CartLine> lines;
  final CartTotals totals;

  @override
  List<Object?> get props => <Object?>[header, lines, totals];
}

/// Builds a receipt from the current cart state and a timestamp.
Receipt buildReceipt(CartState state, DateTime now) {
  return Receipt(header: now, lines: List<CartLine>.from(state.lines), totals: state.totals);
} 