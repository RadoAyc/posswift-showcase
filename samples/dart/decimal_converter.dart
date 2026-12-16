import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

/// Converts [Decimal] to [String] for storage in SQLite/Drift.
/// SQLite doesn't support arbitrary precision decimals natively.
/// Storing as String preserves exact precision.
class DecimalConverter extends TypeConverter<Decimal, String> {
  const DecimalConverter();

  @override
  Decimal fromSql(String fromDb) {
    return Decimal.tryParse(fromDb) ?? Decimal.zero;
  }

  @override
  String toSql(Decimal value) {
    return value.toString();
  }
}
