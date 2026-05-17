import 'package:equatable/equatable.dart';

class Product extends Equatable {

  const Product({
    this.id,
    required this.name,
    required this.sku,
    required this.categoryId,
    required this.purchasePrice,
    required this.salePrice,
    required this.quantity,
    this.reservedQuantity = 0,
    this.averageCost = 0,
    required this.minStock,
    this.description,
    this.createdAt,
  });
  final int? id;
  final String name;
  final String sku;
  final int categoryId;
  final double purchasePrice;
  final double salePrice;
  final int quantity;
  final int reservedQuantity;
  final double averageCost;
  final int minStock;
  final String? description;
  final String? createdAt;

  // ✅ الكمية المتاحة للبيع
  int get availableQuantity => quantity - reservedQuantity;

  // ✅ هل المنتج منخفض المخزون
  bool get isLowStock => availableQuantity <= minStock;

  // ✅ نسخة من المنتج
  Product copyWith({
    int? id,
    String? name,
    String? sku,
    int? categoryId,
    double? purchasePrice,
    double? salePrice,
    int? quantity,
    int? reservedQuantity,
    double? averageCost,
    int? minStock,
    String? description,
    String? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      categoryId: categoryId ?? this.categoryId,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      quantity: quantity ?? this.quantity,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      averageCost: averageCost ?? this.averageCost,
      minStock: minStock ?? this.minStock,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    categoryId,
    purchasePrice,
    salePrice,
    quantity,
    reservedQuantity,
    averageCost,
    minStock,
    description,
    createdAt,
  ];
}
