import 'package:intl/intl.dart';

abstract final class CurrencyFormat {
  static final NumberFormat _idr = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  /// e.g. 1250000 → `Rp1.250.000` (tabular-friendly via the caller’s text style).
  static String rupiah(num amount) => _idr.format(amount);
}
