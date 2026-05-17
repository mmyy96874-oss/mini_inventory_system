import 'package:flutter/material.dart';

import 'package:mini_inventory_system/core/di/injection_container.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/get_sale_items.dart';
import 'package:mini_inventory_system/core/utils/pdf_service.dart';

class SaleDetailsPage extends StatefulWidget {
  const SaleDetailsPage({
    super.key,
    required this.saleId,
    required this.invoiceNumber,
    required this.customerName,
    required this.date,
    required this.total,
  });
  final int saleId;
  final String invoiceNumber;
  final String customerName;
  final String date;
  final double total;

  @override
  State<SaleDetailsPage> createState() => _SaleDetailsPageState();
}

class _SaleDetailsPageState extends State<SaleDetailsPage> {
  List<Map<String, dynamic>> items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final usecase = sl<GetSaleItems>();
    final result = await usecase(widget.saleId);

    if (!mounted) return;

    result.fold(
          (_) => setState(() { items = []; isLoading = false; }),
          (data) => setState(() { items = data; isLoading = false; }),
    );
  }

  double get totalProfit {
    return items.fold(0, (sum, item) => sum + ((item['profit'] as num?)?.toDouble() ?? 0));
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  double _numValue(dynamic value) => (value as num?)?.toDouble() ?? 0;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل الفاتورة'),
          centerTitle: true,
          actions: [
            // ✅ زر تصدير PDF
            IconButton(
              icon: const Icon(Icons.print_rounded),
              onPressed: () {
                PdfService.printInvoice(
                  invoiceNumber: widget.invoiceNumber,
                  customerName: widget.customerName,
                  date: widget.date,
                  total: widget.total,
                  items: items,
                );
              },
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('رقم الفاتورة: ${widget.invoiceNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('العميل: ${widget.customerName}'),
                    Text('التاريخ: ${_formatDate(widget.date)}'),
                    Text('إجمالي المبيعات: ${widget.total.toStringAsFixed(2)}'),
                    Text('إجمالي الربح: ${totalProfit.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('لا توجد عناصر'))
                  : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    child: ListTile(
                      title: Text(item['product_name']?.toString() ?? ''),
                      subtitle: Text(
                        'الكمية: ${item['quantity']}\n'
                            'سعر البيع: ${_numValue(item['unit_price']).toStringAsFixed(2)}\n'
                            'تكلفة المنتج: ${_numValue(item['cost_price']).toStringAsFixed(2)}\n'
                            'إجمالي الصنف: ${_numValue(item['subtotal']).toStringAsFixed(2)}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        'ربح\n${_numValue(item['profit']).toStringAsFixed(2)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}