import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/features/inventory/domain/entities/stock_movement.dart';
import 'package:mini_inventory_system/features/inventory/domain/usecases/get_movements_by_product.dart';

class StockMovementPage extends StatefulWidget {

  const StockMovementPage({super.key, required this.productId});
  final int productId;

  @override
  State<StockMovementPage> createState() => _StockMovementPageState();
}

class _StockMovementPageState extends State<StockMovementPage> {
  List<StockMovement> movements = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    final getMovementsByProduct = sl<GetMovementsByProduct>();
    final result = await getMovementsByProduct(widget.productId);

    result.fold(
      (_) {
        setState(() {
          movements = [];
          isLoading = false;
        });
      },
      (data) {
        setState(() {
          movements = data;
          isLoading = false;
        });
      },
    );
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) {
      return value;
    }

    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _movementTypeLabel(String type) {
    switch (type) {
      case 'SALE':
        return 'بيع';
      case 'PURCHASE':
        return 'شراء';
      case 'ADJUSTMENT':
        return 'تعديل';
      default:
        return type;
    }
  }

  Color _movementColor(String type) {
    switch (type) {
      case 'SALE':
        return Colors.red;
      case 'PURCHASE':
        return Colors.green;
      case 'ADJUSTMENT':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _movementIcon(String type) {
    switch (type) {
      case 'SALE':
        return Icons.remove_circle;
      case 'PURCHASE':
        return Icons.add_circle;
      case 'ADJUSTMENT':
        return Icons.tune;
      default:
        return Icons.swap_horiz;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حركة الصنف'), centerTitle: true),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadMovements,
                child: movements.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 180),
                          Center(child: Text('لا توجد حركات لهذا الصنف')),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: movements.length,
                        itemBuilder: (context, index) {
                          final movement = movements[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _movementColor(movement.type)
                                    .withValues(
                                      alpha: 0.12,
                                    ), // ✅ استبدل withOpacity
                                child: Icon(
                                  _movementIcon(movement.type),
                                  color: _movementColor(movement.type),
                                ),
                              ),
                              title: Text(
                                'نوع الحركة: ${_movementTypeLabel(movement.type)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                'التاريخ: ${_formatDate(movement.date)}\n'
                                'الكمية: ${movement.quantity}\n'
                                'الرصيد بعد الحركة: ${movement.remainingQuantity}',
                              ),
                              isThreeLine: true,
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
