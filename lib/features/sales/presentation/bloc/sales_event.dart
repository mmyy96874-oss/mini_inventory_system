import 'package:equatable/equatable.dart';

import 'package:mini_inventory_system/features/sales/domain/entities/sale.dart';
import 'package:mini_inventory_system/features/sales/domain/entities/sale_item.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object?> get props => [];
}

class CreateSaleEvent extends SalesEvent {

  const CreateSaleEvent({required this.sale, required this.items});
  final Sale sale;
  final List<SaleItem> items;

  @override
  List<Object?> get props => [sale, items];
}
