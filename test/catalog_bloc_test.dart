import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mini_pos_checkout_core/src/catalog/catalog_bloc.dart';

void main() {
  // The bloc reads catalog.json through rootBundle, which needs the test
  // binding before it can load an asset.
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CatalogBloc', () {
    blocTest<CatalogBloc, CatalogState>(
      'emits CatalogLoaded with items from catalog.json',
      build: () => CatalogBloc(),
      act: (CatalogBloc bloc) => bloc.add(const LoadCatalog()),
      wait: const Duration(milliseconds: 100),
      expect: () => <Matcher>[
        isA<CatalogLoaded>().having((CatalogLoaded s) => s.items.length, 'items.length', 20),
      ],
    );
  });
} 