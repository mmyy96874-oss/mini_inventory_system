import 'package:mini_inventory_system/features/products/domain/entities/product.dart';

class ProductModel extends Product {

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      sku: product.sku,
      categoryId: product.categoryId,
      purchasePrice: product.purchasePrice,
      salePrice: product.salePrice,
      quantity: product.quantity,
      reservedQuantity: product.reservedQuantity,
      averageCost: product.averageCost,
      minStock: product.minStock,
      description: product.description,
      createdAt: product.createdAt,
    );
  }
  const ProductModel({
    super.id,
    required super.name,
    required super.sku,
    required super.categoryId,
    required super.purchasePrice,
    required super.salePrice,
    required super.quantity,
    super.reservedQuantity = 0,
    super.averageCost = 0,
    required super.minStock,
    super.description,
    super.createdAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      sku: map['sku'] as String,
      categoryId: map['category_id'] as int,
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      salePrice: (map['sale_price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      reservedQuantity: (map['reserved_quantity'] as num?)?.toInt() ?? 0,
      averageCost: (map['average_cost'] as num?)?.toDouble() ?? 0,
      minStock: map['min_stock'] as int,
      description: map['description'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'sku': sku,
      'category_id': categoryId,
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
      'quantity': quantity,
      'reserved_quantity': reservedQuantity,
      'average_cost': averageCost,
      'min_stock': minStock,
      'description': description,
      'created_at': createdAt,
    };
  }
}
