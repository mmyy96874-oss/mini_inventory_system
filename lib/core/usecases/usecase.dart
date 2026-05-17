import 'package:dartz/dartz.dart';
import 'package:mini_inventory_system/core/error/failures.dart';

// ✅ تم تغيير Type → T
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams {}