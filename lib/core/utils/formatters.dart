import 'package:intl/intl.dart';

final _dateFormatter = DateFormat('yyyy/MM/dd HH:mm');
final _shortNumber = NumberFormat.compact();

String formatDateTime(DateTime value) => _dateFormatter.format(value.toLocal());

String formatPullBudget(int value) => _shortNumber.format(value);

String formatPercent(double value) => '${(value * 100).toStringAsFixed(1)}%';
