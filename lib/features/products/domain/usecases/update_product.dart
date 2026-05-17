import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';
import 'package:mini_inventory_system/core/usecases/usecase.dart';
import 'package:mini_inventory_system/core/utils/validators.dart';
import 'package:mini_inventory_system/features/products/domain/entities/product.dart';
import 'package:mini_inventory_system/features/products/domain/repositories/product_repository.dart';

// ✅ Type = Product
class UpdateProduct implements UseCase<Product, Product> {

  UpdateProduct(this.repository);
  final ProductRepository repository;

  @override
  Future<Either<Failure, Product>> call(Product params) async {
    if (params.id == null) {
      return const Left(ValidationFailure('معرف المنتج مطلوب للتعديل'));
    }

    if (!Validators.isTextValid(params.name)) {
      return const Left(ValidationFailure('اسم المنتج مطلوب'));
    }

    if (!Validators.isTextValid(params.sku)) {
      return const Left(ValidationFailure('رمز المنتج مطلوب'));
    }

    if (params.categoryId <= 0) {
      return const Left(ValidationFailure('يجب اختيار التصنيف'));
    }

    if (!Validators.isPriceValid(params.purchasePrice)) {
      return const Left(ValidationFailure('سعر الشراء غير صالح'));
    }

    if (!Validators.isPriceValid(params.salePrice)) {
      return const Left(ValidationFailure('سعر البيع غير صالح'));
    }

    if (!Validators.isQuantityValid(params.quantity)) {
      return const Left(ValidationFailure('الكمية غير صالحة'));
    }

    if (!Validators.isQuantityValid(params.minStock)) {
      return const Left(ValidationFailure('الحد الأدنى غير صالح'));
    }

    return await repository.updateProduct(params);
  }
}
