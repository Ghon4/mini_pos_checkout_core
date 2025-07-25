import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'item.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Events for CatalogBloc
abstract class CatalogEvent extends Equatable {
  const CatalogEvent();
  @override
  List<Object?> get props => <Object?>[];
}

/// Event to load the catalog
class LoadCatalog extends CatalogEvent {
  const LoadCatalog();
}

/// States for CatalogBloc
abstract class CatalogState extends Equatable {
  const CatalogState();
  @override
  List<Object?> get props => <Object?>[];
}

/// State when catalog is loaded
class CatalogLoaded extends CatalogState {
  const CatalogLoaded(this.items);
  final List<Item> items;
  @override
  List<Object?> get props => <Object?>[items];
}

/// Bloc for catalog
class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc() : super(const CatalogLoaded(<Item>[])) {
    on<LoadCatalog>((LoadCatalog event, Emitter<CatalogState> emit) async {
      final String jsonString = await rootBundle.loadString('assets/catalog.json');
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      final List<Item> items = jsonList.map<Item>((dynamic e) => Item.fromJson(e as Map<String, dynamic>)).toList();
      emit(CatalogLoaded(items));
    });
  }
} 