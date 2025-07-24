import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mini_pos_checkout_core/src/cart/cart_bloc.dart';
import 'package:mini_pos_checkout_core/src/cart/models.dart';
import 'package:mini_pos_checkout_core/src/catalog/item.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

final Item itemA = Item(id: 'a', name: 'A', price: 10.0);
final Item itemB = Item(id: 'b', name: 'B', price: 20.0);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp();
    HydratedBloc.storage = await HydratedStorage.build(storageDirectory: dir);
  });
  setUp(() async {
    await HydratedBloc.storage.clear();
  });
  group('CartBloc', () {
    blocTest<CartBloc, CartState>(
      'Two different items → correct totals',
      build: () => CartBloc(),
      act: (bloc) {
        bloc.add(AddItem(itemA));
        bloc.add(AddItem(itemB));
      },
      expect: () => [
        isA<CartState>().having((s) => s.totals.grandTotal, 'grandTotal', 11.5),
        isA<CartState>().having((s) => s.totals.grandTotal, 'grandTotal', 34.5),
      ],
    );

    blocTest<CartBloc, CartState>(
      'Qty + discount changes update totals',
      build: () => CartBloc(),
      act: (bloc) {
        bloc.add(AddItem(itemA));
        bloc.add(ChangeQty('a', 3));
        bloc.add(ChangeDiscount('a', 0.5));
      },
      expect: () => [
        isA<CartState>().having((s) => s.totals.grandTotal, 'grandTotal', 11.5),
        isA<CartState>().having((s) => s.totals.grandTotal, 'grandTotal', 34.5),
        isA<CartState>().having((s) => s.totals.grandTotal, 'grandTotal', 17.25),
      ],
    );

    blocTest<CartBloc, CartState>(
      'Clearing cart resets state',
      build: () => CartBloc(),
      act: (bloc) {
        bloc.add(AddItem(itemA));
        bloc.add(ClearCart());
      },
      expect: () => [
        isA<CartState>().having((s) => s.lines.isNotEmpty, 'lines.isNotEmpty', true),
        isA<CartState>().having((s) => s.lines.isEmpty, 'lines.isEmpty', true),
      ],
    );
  });
} 