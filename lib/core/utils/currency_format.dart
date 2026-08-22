import 'package:intl/intl.dart';

abstract final class CurrencyFormat {
  static final NumberFormat _idr = NumberFormat.decimalPattern('id_ID');

  /// e.g. 1250000 → `Rp1.250.000`
  static String rupiah(num amount) => 'Rp${_idr.format(amount.round())}';
}
