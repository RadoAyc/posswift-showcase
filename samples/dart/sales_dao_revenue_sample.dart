// Sample: Drift DAO aggregation with exact Decimal arithmetic.
// Extracted from a commercial Flutter POS codebase for portfolio review.
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pos_ui_dev/core/database/app_database.dart';
import 'package:pos_ui_dev/core/database/tables/sales_table.dart';
import 'package:pos_ui_dev/core/utils/payment_constants.dart';
import 'package:pos_ui_dev/core/utils/sale_constants.dart';

part 'sales_dao.g.dart';

@DriftAccessor(tables: [Sales, SaleItems])
class SalesDao extends DatabaseAccessor<AppDatabase> with _$SalesDaoMixin {
  SalesDao(super.db);

  Future<void> insertSale(Sale sale, List<SaleItem> items) {
    return transaction(() async {
      await into(sales).insert(sale);
      for (var item in items) {
        await into(saleItems).insert(item);
      }
    });
  }

  Future<List<Sale>> getAllSales() => select(sales).get();

  Future<List<SaleItem>> getItemsForSale(String saleId) {
    return (select(saleItems)..where((tbl) => tbl.saleId.equals(saleId))).get();
  }

  // --- Reports Query ---

  Future<Decimal> getRevenue({
    DateTime? start,
    DateTime? end,
    String? cashierId,
    bool onlyCredit = false,
    bool excludeHeldSales = true,
  }) async {
    // Aggregation in Dart for precision
    final query = select(sales);

    if (start != null) {
      query.where((tbl) => tbl.date.isBiggerOrEqualValue(start));
    }
    if (end != null) {
      query.where((tbl) => tbl.date.isSmallerOrEqualValue(end));
    }
    if (cashierId != null) {
      query.where((tbl) => tbl.cashierId.equals(cashierId));
    }
    if (onlyCredit) {
      query.where(
        (tbl) => tbl.paymentMethod.isIn(PaymentConstants.creditMethods),
      );
    }
    if (excludeHeldSales) {
      query.where(
        (tbl) => tbl.status.isNotIn(SaleConstants.nonRevenueStatuses),
      );
    }

    final rows = await query.get();

    // Sum in Dart using Decimal
    var total = Decimal.zero;
    for (var row in rows) {
      total += row.totalAmount;
    }

    return total;
  }
