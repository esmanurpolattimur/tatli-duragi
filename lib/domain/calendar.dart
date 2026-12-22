import 'rules.dart';
import 'tuning.dart';

/// Section 9: in-game clock and calendar. [day] counts from 1.
class GameClock {
  const GameClock({required this.day, this.minute = Rules.openMinute});

  final int day;

  /// Minutes since midnight, moving in [Rules.minutesPerStep] steps.
  final int minute;

  int get season => ((day - 1) % Tuning.daysPerYear) ~/ Tuning.daysPerSeason; // 0-3
  int get dayOfSeason => (day - 1) % Tuning.daysPerSeason + 1;
  int get year => (day - 1) ~/ Tuning.daysPerYear + 1;

  /// After 20:00 no new customers arrive.
  bool get acceptsCustomers => minute < Rules.closeMinute;

  GameClock step() => GameClock(day: day, minute: (minute + Rules.minutesPerStep).clamp(Rules.openMinute, Rules.closeMinute));
  GameClock nextDay() => GameClock(day: day + 1);

  /// Steps in a full day; with 8 s per step a day lasts about 10 minutes.
  static int get stepsPerDay => (Rules.closeMinute - Rules.openMinute) ~/ Rules.minutesPerStep;

  String get hhmm => '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
}
