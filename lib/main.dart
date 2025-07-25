import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mini_pos_checkout_core/src/catalog/catalog_bloc.dart';
import 'package:mini_pos_checkout_core/src/cart/cart_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'presentation/ui/mini_pos_home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final HydratedStorage storage = await HydratedStorage.build(
    storageDirectory: await getApplicationDocumentsDirectory(),
  );
  HydratedBloc.storage = storage;
  runApp(const MiniPosDemoApp());
}

class MiniPosDemoApp extends StatelessWidget {
  const MiniPosDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<CatalogBloc>(create: (_) => CatalogBloc()..add(const LoadCatalog())),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
      ],
      child: MaterialApp(
        title: 'Mini-POS Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const MiniPosHomePage(),
      ),
    );
  }
}
