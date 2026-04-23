import 'package:intl/intl.dart';

/// Utilidades para formatear fechas
class DateFormatter {
  /// Formatea una fecha en formato dd/MM/yyyy
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Formatea una hora en formato HH:mm
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Formatea una fecha y hora en formato dd/MM/yyyy HH:mm
  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  /// Formatea una fecha en formato largo: "lunes, 1 de enero de 2024"
  static String formatLongDate(DateTime date) {
    return DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es_ES').format(date);
  }

  /// Retorna el nombre del día de la semana
  static String getDayName(DateTime date) {
    return DateFormat('EEEE', 'es_ES').format(date);
  }

  /// Retorna el nombre del mes
  static String getMonthName(DateTime date) {
    return DateFormat('MMMM', 'es_ES').format(date);
  }
}
