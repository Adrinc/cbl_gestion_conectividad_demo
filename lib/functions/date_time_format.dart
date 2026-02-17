import 'month_name.dart';

String dateTimeFormat(DateTime? date) {
  if (date == null) {
    return '-';
  }

  // Formato: "12 de febrero del 2026 a las 11:00 AM"
  final day = date.day;
  final month = monthName(date.month).toLowerCase();
  final year = date.year;
  final hour = date.hour;
  final minute = date.minute.toString().padLeft(2, '0');

  // Determinar AM/PM
  String period;
  int displayHour;

  if (hour == 0) {
    displayHour = 12;
    period = 'AM';
  } else if (hour < 12) {
    displayHour = hour;
    period = 'AM';
  } else if (hour == 12) {
    displayHour = 12;
    period = 'PM';
  } else {
    displayHour = hour - 12;
    period = 'PM';
  }

  return '$day de $month del $year a las $displayHour:$minute $period';
}
