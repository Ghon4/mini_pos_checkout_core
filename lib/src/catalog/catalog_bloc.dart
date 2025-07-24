import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'item.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Events for CatalogBloc
abstract class CatalogEvent extends Equatable {
  const CatalogEvent();
  @override
  List<Object?> get props => [];
}

/// Event to load the catalog
class LoadCatalog extends CatalogEvent {}

/// States for CatalogBloc
abstract class CatalogState extends Equatable {
  const CatalogState();
  @override
  List<Object?> get props => [];
}

/// State when catalog is loaded
class CatalogLoaded extends CatalogState {
  final List<Item> items;
  const CatalogLoaded(this.items);
  @override
  List<Object?> get props => [items];
}

/// Bloc for catalog
class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc() : super(const CatalogLoaded([])) {
    on<LoadCatalog>((event, emit) async {
      final jsonString = await rootBundle.loadString('assets/catalog.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      final items = jsonList.map((e) => Item.fromJson(e)).toList();
      emit(CatalogLoaded(items));
    });
  }
} 