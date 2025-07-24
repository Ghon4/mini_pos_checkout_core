import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mini_pos_checkout_core/src/catalog/catalog_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('CatalogBloc', () {
    blocTest<CatalogBloc, CatalogState>(
      'emits CatalogLoaded with items from catalog.json',
      build: () => CatalogBloc(),
      act: (bloc) => bloc.add(LoadCatalog()),
      wait: const Duration(milliseconds: 100),
      expect: () => [
        isA<CatalogLoaded>().having((s) => s.items.length, 'items.length', 20),
      ],
    );
  });
} 