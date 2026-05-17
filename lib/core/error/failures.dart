abstract class Failure {

  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class StockFailure extends Failure {
  const StockFailure(super.message);
}

class CreditLimitFailure extends Failure {
  const CreditLimitFailure(super.message);
}

class InsufficientStockFailure extends Failure {
  const InsufficientStockFailure(super.message);
}
