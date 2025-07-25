import 'package:equatable/equatable.dart';
import '../catalog/item.dart';
import 'models.dart';
import 'dart:math';
import 'package:collection/collection.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Events for CartBloc
abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => <Object?>[];
}

class AddItem extends CartEvent {
  const AddItem(this.item);
  final Item item;
  @override
  List<Object?> get props => <Object?>[item];
}

class RemoveItem extends CartEvent {
  const RemoveItem(this.itemId);
  final String itemId;
  @override
  List<Object?> get props => <Object?>[itemId];
}

class ChangeQty extends CartEvent {
  const ChangeQty(this.itemId, this.qty);
  final String itemId;
  final int qty;
  @override
  List<Object?> get props => <Object?>[itemId, qty];
}

class ChangeDiscount extends CartEvent {
  const ChangeDiscount(this.itemId, this.discount);
  final String itemId;
  final double discount;
  @override
  List<Object?> get props => <Object?>[itemId, discount];
}

class ClearCart extends CartEvent {
  const ClearCart();
}
class UndoCart extends CartEvent {
  const UndoCart();
}
class RedoCart extends CartEvent {
  const RedoCart();
}

CartTotals _calculateTotals(List<CartLine> lines) {
  final double subtotal = lines.fold<double>(0.0, (double sum, CartLine l) => sum + l.lineNet);
  final double vat = double.parse((subtotal * 0.15).toStringAsFixed(2));
  final double grandTotal = double.parse((subtotal + vat).toStringAsFixed(2));
  return CartTotals(
    subtotal: double.parse(subtotal.toStringAsFixed(2)),
    vat: vat,
    grandTotal: grandTotal,
  );
}

/// Bloc for cart with undo/redo support and hydration
class CartBloc extends HydratedBloc<CartEvent, CartState> {
  CartBloc() : super(CartState.empty()) {
    on<AddItem>(_onAddItem);
    on<RemoveItem>(_onRemoveItem);
    on<ChangeQty>(_onChangeQty);
    on<ChangeDiscount>(_onChangeDiscount);
    on<ClearCart>(_onClearCart);
    on<UndoCart>(_onUndoCart);
    on<RedoCart>(_onRedoCart);
  }
  final List<CartState> _history = <CartState>[];
  final List<CartState> _redoStack = <CartState>[];

  @override
  CartState? fromJson(Map<String, dynamic> json) {
    try {
      final List<CartLine> lines = (json['lines'] as List)
          .map((dynamic e) => CartLine(
                item: Item.fromJson(e['item'] as Map<String, dynamic>),
                qty: e['qty'] as int,
                discount: (e['discount'] as num).toDouble(),
              ))
          .toList();
      final CartTotals totals = CartTotals(
        subtotal: (json['totals']['subtotal'] as num).toDouble(),
        vat: (json['totals']['vat'] as num).toDouble(),
        grandTotal: (json['totals']['grandTotal'] as num).toDouble(),
      );
      return CartState(lines: lines, totals: totals);
    } catch (_) {
      return CartState.empty();
    }
  }

  @override
  Map<String, dynamic>? toJson(CartState state) {
    return <String, dynamic>{
      'lines': state.lines
          .map((CartLine l) => <String, dynamic>{
                'item': l.item.toJson(),
                'qty': l.qty,
                'discount': l.discount,
              })
          .toList(),
      'totals': <String, dynamic>{
        'subtotal': state.totals.subtotal,
        'vat': state.totals.vat,
        'grandTotal': state.totals.grandTotal,
      },
    };
  }

  // Event handlers
  void _onAddItem(AddItem event, Emitter<CartState> emit) {
    _history.add(state);
    _redoStack.clear();
    final CartLine? existing = state.lines.firstWhereOrNull(
      (CartLine l) => l.item.id == event.item.id,
    );
    final List<CartLine> newLines = existing == null
        ? (List<CartLine>.from(state.lines)..add(CartLine(item: event.item, qty: 1)))
        : state.lines
            .map((CartLine l) => l.item.id == event.item.id
                ? CartLine(item: l.item, qty: l.qty + 1, discount: l.discount)
                : l)
            .toList();
    emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
  }

  void _onRemoveItem(RemoveItem event, Emitter<CartState> emit) {
    _history.add(state);
    _redoStack.clear();
    final List<CartLine> newLines = state.lines.where((CartLine l) => l.item.id != event.itemId).toList();
    emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
  }

  void _onChangeQty(ChangeQty event, Emitter<CartState> emit) {
    _history.add(state);
    _redoStack.clear();
    final List<CartLine> newLines = state.lines
        .map((CartLine l) => l.item.id == event.itemId
            ? CartLine(item: l.item, qty: max(1, event.qty), discount: l.discount)
            : l)
        .toList();
    emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
  }

  void _onChangeDiscount(ChangeDiscount event, Emitter<CartState> emit) {
    _history.add(state);
    _redoStack.clear();
    final List<CartLine> newLines = state.lines
        .map((CartLine l) => l.item.id == event.itemId
            ? CartLine(item: l.item, qty: l.qty, discount: event.discount)
            : l)
        .toList();
    emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    _history.add(state);
    _redoStack.clear();
    emit(CartState.empty());
  }

  void _onUndoCart(UndoCart event, Emitter<CartState> emit) {
    if (_history.isNotEmpty) {
      _redoStack.add(state);
      emit(_history.removeLast());
    }
  }

  void _onRedoCart(RedoCart event, Emitter<CartState> emit) {
    if (_redoStack.isNotEmpty) {
      _history.add(state);
      emit(_redoStack.removeLast());
    }
  }
} 