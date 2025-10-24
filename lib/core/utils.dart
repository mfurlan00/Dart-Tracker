import "package:intl/intl.dart";
import "package:uuid/uuid.dart";

import '../data/models/game_type.dart';

final Uuid _uuid = const Uuid();
final DateFormat _dateFormatter = DateFormat.yMMMMd('es_ES');
final DateFormat _shortDateFormatter = DateFormat.yMd('es_ES');

String generateId() => _uuid.v4();

String formatDate(DateTime date) => _dateFormatter.format(date);

String formatShortDate(DateTime date) => _shortDateFormatter.format(date);

String formatScore(int score) => score.toString();

String formatDouble(double value, {int decimals = 1}) {
  return value.toStringAsFixed(decimals);
}

String formatPercent(double value, {int decimals = 1}) {
  return '${value.toStringAsFixed(decimals)}%';
}

String matchTitle(GameType type, DateTime date) {
  return '${type.label} • ${formatShortDate(date)}';
}

List<String> rotateStartingOrder(List<String> playerIds, String? startingPlayerId) {
  if (startingPlayerId == null || !playerIds.contains(startingPlayerId)) {
    return playerIds;
  }
  final index = playerIds.indexOf(startingPlayerId);
  return [...playerIds.sublist(index), ...playerIds.sublist(0, index)];
}