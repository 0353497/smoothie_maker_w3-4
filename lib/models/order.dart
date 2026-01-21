import 'package:smoothie_maker/models/ingredient.dart';

class Order {
  final int id;
  final String name;
  final Ingredient? base;
  final List<Ingredient> fruits;
  final List<Ingredient> supplements;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.name,
    this.base,
    this.fruits = const [],
    this.supplements = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Order copyWith({
    int? id,
    String? name,
    Ingredient? base = _nullValue,
    List<Ingredient>? fruits,
    List<Ingredient>? supplements,
    DateTime? createdAt,
  }) {
    return Order(
      id: id ?? this.id,
      name: name ?? this.name,
      base: base == _nullValue ? this.base : base,
      fruits: fruits ?? this.fruits,
      supplements: supplements ?? this.supplements,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static const _nullValue = null;
}
