import 'package:bloc/bloc.dart';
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
  List<Object?> get props => [];
}

class AddItem extends CartEvent {
  final Item item;
  const AddItem(this.item);
  @override
  List<Object?> get props => [item];
}

class RemoveItem extends CartEvent {
  final String itemId;
  const RemoveItem(this.itemId);
  @override
  List<Object?> get props => [itemId];
}

class ChangeQty extends CartEvent {
  final String itemId;
  final int qty;
  const ChangeQty(this.itemId, this.qty);
  @override
  List<Object?> get props => [itemId, qty];
}

class ChangeDiscount extends CartEvent {
  final String itemId;
  final double discount;
  const ChangeDiscount(this.itemId, this.discount);
  @override
  List<Object?> get props => [itemId, discount];
}

class ClearCart extends CartEvent {}

/// Undo last cart action
class UndoCart extends CartEvent {}

/// Redo last undone cart action
class RedoCart extends CartEvent {}

CartTotals _calculateTotals(List<CartLine> lines) {
  final subtotal = lines.fold(0.0, (sum, l) => sum + l.lineNet);
  final vat = double.parse((subtotal * 0.15).toStringAsFixed(2));
  final grandTotal = double.parse((subtotal + vat).toStringAsFixed(2));
  return CartTotals(
    subtotal: double.parse(subtotal.toStringAsFixed(2)),
    vat: vat,
    grandTotal: grandTotal,
  );
}

/// Bloc for cart with undo/redo support and hydration
class CartBloc extends HydratedBloc<CartEvent, CartState> {
  final List<CartState> _history = [];
  final List<CartState> _redoStack = [];

  CartBloc() : super(CartState.empty()) {
    on<AddItem>((event, emit) {
      _history.add(state);
      _redoStack.clear();
      final existing = state.lines.firstWhereOrNull(
        (l) => l.item.id == event.item.id,
      );
      List<CartLine> newLines;
      if (existing == null) {
        newLines = List<CartLine>.from(state.lines)
          ..add(CartLine(item: event.item, qty: 1));
      } else {
        newLines = state.lines
            .map((l) => l.item.id == event.item.id
                ? CartLine(item: l.item, qty: l.qty + 1, discount: l.discount)
                : l)
            .toList();
      }
      emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
    });
    on<RemoveItem>((event, emit) {
      _history.add(state);
      _redoStack.clear();
      final newLines = state.lines.where((l) => l.item.id != event.itemId).toList();
      emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
    });
    on<ChangeQty>((event, emit) {
      _history.add(state);
      _redoStack.clear();
      List<CartLine> newLines = state.lines
          .map((l) => l.item.id == event.itemId
              ? CartLine(item: l.item, qty: max(1, event.qty), discount: l.discount)
              : l)
          .toList();
      emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
    });
    on<ChangeDiscount>((event, emit) {
      _history.add(state);
      _redoStack.clear();
      List<CartLine> newLines = state.lines
          .map((l) => l.item.id == event.itemId
              ? CartLine(item: l.item, qty: l.qty, discount: event.discount)
              : l)
          .toList();
      emit(CartState(lines: newLines, totals: _calculateTotals(newLines)));
    });
    on<ClearCart>((event, emit) {
      _history.add(state);
      _redoStack.clear();
      emit(CartState.empty());
    });
    on<UndoCart>((event, emit) {
      if (_history.isNotEmpty) {
        _redoStack.add(state);
        emit(_history.removeLast());
      }
    });
    on<RedoCart>((event, emit) {
      if (_redoStack.isNotEmpty) {
        _history.add(state);
        emit(_redoStack.removeLast());
      }
    });
  }

  @override
  CartState? fromJson(Map<String, dynamic> json) {
    try {
      final lines = (json['lines'] as List)
          .map((e) => CartLine(
                item: Item.fromJson(e['item']),
                qty: e['qty'],
                discount: (e['discount'] as num).toDouble(),
              ))
          .toList();
      final totals = CartTotals(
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
    return {
      'lines': state.lines
          .map((l) => {
                'item': l.item.toJson(),
                'qty': l.qty,
                'discount': l.discount,
              })
          .toList(),
      'totals': {
        'subtotal': state.totals.subtotal,
        'vat': state.totals.vat,
        'grandTotal': state.totals.grandTotal,
      },
    };
  }
} 