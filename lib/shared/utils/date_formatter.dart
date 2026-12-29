import 'package:intl/intl.dart';

/// Utilidades de formateo de fechas en español para la UI y etiquetas QR.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _dateOnly = DateFormat('dd/MM/yyyy');

  static String formatDateTime(DateTime? value) {
    if (value == null) return 'Sin fecha';
    return _dateTime.format(value);
  }

  static String formatDate(DateTime? value) {
    if (value == null) return 'No registrada';
    return _dateOnly.format(value);
  }
}
