import 'package:intl/intl.dart';

/// Single place for how timestamps are displayed, so the format can be
/// changed once instead of hunting through every widget that shows a date.
class DateTimeFormatter {
  DateTimeFormatter._();

  static final DateFormat _format = DateFormat('dd MMM yyyy, hh:mm:ss a');

  static String format(DateTime timestamp) => _format.format(timestamp);
}
