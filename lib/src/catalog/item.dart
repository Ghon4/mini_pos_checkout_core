import 'package:equatable/equatable.dart';

/// Represents a product in the catalog.
///
/// Immutable, value-equality, public for import in tests.
class Item extends Equatable {
  const Item({required this.id, required this.name, required this.price});

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json['id'] as String,
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
      );
  final String id;
  final String name;
  final double price;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'price': price,
      };

  @override
  List<Object?> get props => <Object?>[id, name, price];
} 