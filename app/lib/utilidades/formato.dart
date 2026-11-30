import 'package:intl/intl.dart';

final NumberFormat _pesos = NumberFormat.currency(
  locale: 'es_MX',
  symbol: '\$',
  decimalDigits: 0,
);

/// 179900 -> "$179,900"
String formatoPrecio(double precio) => _pesos.format(precio);

/// Fecha con hora, por ejemplo "30 nov 2026, 08:35".
String formatoFecha(DateTime fecha) =>
    DateFormat("d MMM yyyy, HH:mm", 'es_MX').format(fecha);
