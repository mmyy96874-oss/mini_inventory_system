import 'package:get_it/get_it.dart';

import 'package:mini_inventory_system/core/database/database_helper.dart';

// ================= Categories =================
import 'package:mini_inventory_system/features/categories/data/datasources/category_local_data_source.dart';
import 'package:mini_inventory_system/features/categories/data/repositories/category_repository_impl.dart';
import 'package:mini_inventory_system/features/categories/domain/repositories/category_repository.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/add_category.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/get_categories.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/update_category.dart';
import 'package:mini_inventory_system/features/categories/domain/usecases/delete_category.dart';

// ================= Products =================
import 'package:mini_inventory_system/features/products/data/datasources/product_local_data_source.dart';
import 'package:mini_inventory_system/features/products/data/repositories/product_repository_impl.dart';
import 'package:mini_inventory_system/features/products/domain/repositories/product_repository.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/add_product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/get_products.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/update_product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/delete_product.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/search_products.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/filter_products_by_category.dart';
import 'package:mini_inventory_system/features/products/domain/usecases/search_and_filter_products.dart';

// ================= Customers =================
import 'package:mini_inventory_system/features/customers/data/datasources/customer_local_data_source.dart';
import 'package:mini_inventory_system/features/customers/data/repositories/customer_repository_impl.dart';
import 'package:mini_inventory_system/features/customers/domain/repositories/customer_repository.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/add_customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/get_customers.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/update_customer.dart';
import 'package:mini_inventory_system/features/customers/domain/usecases/delete_customer.dart';

// ================= Sales =================
import 'package:mini_inventory_system/features/sales/data/datasources/sales_local_data_source.dart';
import 'package:mini_inventory_system/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_repository.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sale.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/get_all_sales.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/get_sale_items.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sale_from_order.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sale_from_quotation.dart';

// ================= Inventory =================
import 'package:mini_inventory_system/features/inventory/data/datasources/stock_movement_local_data_source.dart';
import 'package:mini_inventory_system/features/inventory/data/repositories/stock_movement_repository_impl.dart';
import 'package:mini_inventory_system/features/inventory/domain/repositories/stock_movement_repository.dart';
import 'package:mini_inventory_system/features/inventory/domain/usecases/get_movements_by_product.dart';

// ================= Quotations =================
import 'package:mini_inventory_system/features/quotations/data/datasources/quotation_local_data_source.dart';
import 'package:mini_inventory_system/features/quotations/data/repositories/quotation_repository_impl.dart';
import 'package:mini_inventory_system/features/quotations/domain/repositories/quotation_repository.dart';
import 'package:mini_inventory_system/features/quotations/domain/usecases/create_quotation.dart';
import 'package:mini_inventory_system/features/quotations/domain/usecases/get_all_quotations.dart';
import 'package:mini_inventory_system/features/quotations/domain/usecases/get_quotation_items.dart';

// ================= Sales Order =================
import 'package:mini_inventory_system/features/sales/data/datasources/sales_order_local_data_source.dart';
import 'package:mini_inventory_system/features/sales/data/repositories/sales_order_repository_impl.dart';
import 'package:mini_inventory_system/features/sales/domain/repositories/sales_order_repository.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/create_sales_order.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/get_all_sales_orders.dart';
import 'package:mini_inventory_system/features/sales/domain/usecases/get_dashboard_summary.dart';

// ================= Suppliers 🆕 =================
import 'package:mini_inventory_system/features/suppliers/data/datasources/supplier_local_data_source.dart';
import 'package:mini_inventory_system/features/suppliers/data/repositories/supplier_repository_impl.dart';
import 'package:mini_inventory_system/features/suppliers/domain/repositories/supplier_repository.dart';
import 'package:mini_inventory_system/features/suppliers/domain/usecases/get_suppliers.dart';
import 'package:mini_inventory_system/features/suppliers/domain/usecases/add_supplier.dart';
import 'package:mini_inventory_system/features/suppliers/domain/usecases/update_supplier.dart';
import 'package:mini_inventory_system/features/suppliers/domain/usecases/delete_supplier.dart';

// ================= Purchases 🆕 =================
import 'package:mini_inventory_system/features/purchases/data/datasources/purchase_local_data_source.dart';
import 'package:mini_inventory_system/features/purchases/data/repositories/purchase_repository_impl.dart';
import 'package:mini_inventory_system/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:mini_inventory_system/features/purchases/domain/usecases/create_purchase.dart';
import 'package:mini_inventory_system/features/purchases/domain/usecases/get_all_purchases.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Core
  sl.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());

  // ================= Categories =================
  sl.registerLazySingleton<CategoryLocalDataSource>(() => CategoryLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetCategories(sl()));
  sl.registerLazySingleton(() => AddCategory(sl()));
  sl.registerLazySingleton(() => UpdateCategory(sl()));
  sl.registerLazySingleton(() => DeleteCategory(sl()));

  // ================= Products =================
  sl.registerLazySingleton<ProductLocalDataSource>(() => ProductLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetProducts(sl()));
  sl.registerLazySingleton(() => AddProduct(sl()));
  sl.registerLazySingleton(() => UpdateProduct(sl()));
  sl.registerLazySingleton(() => DeleteProduct(sl()));
  sl.registerLazySingleton(() => SearchProducts(sl()));
  sl.registerLazySingleton(() => FilterProductsByCategory(sl()));
  sl.registerLazySingleton(() => SearchAndFilterProducts(sl()));

  // ================= Customers =================
  sl.registerLazySingleton<CustomerLocalDataSource>(() => CustomerLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<CustomerRepository>(() => CustomerRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetCustomers(sl()));
  sl.registerLazySingleton(() => AddCustomer(sl()));
  sl.registerLazySingleton(() => UpdateCustomer(sl()));
  sl.registerLazySingleton(() => DeleteCustomer(sl()));

  // ================= Sales =================
  sl.registerLazySingleton<SalesLocalDataSource>(() => SalesLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<SalesRepository>(() => SalesRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateSale(sl()));
  sl.registerLazySingleton(() => GetAllSales(sl()));
  sl.registerLazySingleton(() => GetSaleItems(sl()));
  sl.registerLazySingleton(() => CreateSaleFromOrder(sl()));
  sl.registerLazySingleton(() => CreateSaleFromQuotation(sl()));
  sl.registerLazySingleton(() => GetDashboardSummary(sl()));

  // ================= Inventory =================
  sl.registerLazySingleton<StockMovementLocalDataSource>(() => StockMovementLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<StockMovementRepository>(() => StockMovementRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetMovementsByProduct(sl()));

  // ================= Quotations =================
  sl.registerLazySingleton<QuotationLocalDataSource>(() => QuotationLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<QuotationRepository>(() => QuotationRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateQuotation(sl()));
  sl.registerLazySingleton(() => GetAllQuotations(sl()));
  sl.registerLazySingleton(() => GetQuotationItems(sl()));

  // ================= Sales Order =================
  sl.registerLazySingleton<SalesOrderLocalDataSource>(() => SalesOrderLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<SalesOrderRepository>(() => SalesOrderRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateSalesOrder(sl()));
  sl.registerLazySingleton(() => GetAllSalesOrders(sl()));

  // ================= Suppliers 🆕 =================
  sl.registerLazySingleton<SupplierLocalDataSource>(() => SupplierLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<SupplierRepository>(() => SupplierRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetSuppliers(sl()));
  sl.registerLazySingleton(() => AddSupplier(sl()));
  sl.registerLazySingleton(() => UpdateSupplier(sl()));
  sl.registerLazySingleton(() => DeleteSupplier(sl()));

  // ================= Purchases 🆕 =================
  sl.registerLazySingleton<PurchaseLocalDataSource>(() => PurchaseLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<PurchaseRepository>(() => PurchaseRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreatePurchase(sl()));
  sl.registerLazySingleton(() => GetAllPurchases(sl()));
}