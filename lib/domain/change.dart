import 'dart:math';

import 'models.dart';
import 'tuning.dart';

/// Section 7: the four "para üstü" settings.
enum ChangeDifficulty {
  /// "Saymak istemiyorum": change is given automatically, tip unaffected.
  auto,

  /// Amount shown, change is a whole number.
  easy,

  /// Amount hidden, change is a multiple of 0,50. Default.
  normal,

  /// Amount hidden, change is a multiple of 0,05.
  hard,
}

/// Till denominations, cents: notes 1, 2, 5, 10 and coins 0,05 0,10 0,25 0,50.
const List<int> noteCents = [100, 200, 500, 1000];
const List<int> coinCents = [5, 10, 25, 50];
const List<int> allDenominations = [5, 10, 25, 50, 100, 200, 500, 1000];

int changeStep(ChangeDifficulty d) => switch (d) {
      ChangeDifficulty.easy => Tuning.changeStepEasy,
      ChangeDifficulty.auto || ChangeDifficulty.normal => Tuning.changeStepNormal,
      ChangeDifficulty.hard => Tuning.changeStepHard,
    };

bool showsChangeAmount(ChangeDifficulty d) => d == ChangeDifficulty.easy || d == ChangeDifficulty.auto;

PaymentMethod pickPaymentMethod(Random rng) => rng.nextDouble() < Tuning.cardShare ? PaymentMethod.card : PaymentMethod.cash;

/// What the customer hands over for [due] cents: always more than [due], and
/// the change is a positive multiple of the difficulty's step. Prefers a
/// natural amount (next 1, 5, 10, 20, 50); otherwise the customer adds coins
/// so the change comes out round, as people do.
int customerPayment(int due, ChangeDifficulty d, Random rng) {
  if (due <= 0) throw ArgumentError.value(due, 'due', 'must be positive');
  if (due % Tuning.changeStepHard != 0) throw ArgumentError.value(due, 'due', 'must be a multiple of 5 cents');
  final step = changeStep(d);
  final natural = <int>{};
  for (final unit in const [100, 500, 1000, 2000, 5000]) {
    final c = ((due ~/ unit) + 1) * unit;
    if ((c - due) % step == 0) natural.add(c);
  }
  if (natural.isNotEmpty) {
    final list = natural.toList()..sort();
    return list[rng.nextInt(min(3, list.length))];
  }
  return due + step * (1 + rng.nextInt(max(1, 1000 ~/ step)));
}

/// Fewest pieces that make [cents]; used by the auto setting and hints.
List<int> makeChange(int cents) {
  final out = <int>[];
  var left = cents;
  for (final d in allDenominations.reversed) {
    while (left >= d) {
      out.add(d);
      left -= d;
    }
  }
  if (left != 0) throw ArgumentError.value(cents, 'cents', 'not payable in 5 cent steps');
  return out;
}

enum ChangeOutcome {
  /// Exactly right.
  exact,

  /// Too little; the customer asks once for the rest.
  shortWarned,

  /// Too little after the warning: final, no tip.
  shortFinal,

  /// Too much: final, no tip, the extra leaves the till.
  over,
}

class ChangeAttempt {
  const ChangeAttempt(this.outcome, this.difference);
  final ChangeOutcome outcome;

  /// Cents missing (short) or overpaid (over); 0 when exact.
  final int difference;
  bool get isFinal => outcome != ChangeOutcome.shortWarned;
  bool get correct => outcome == ChangeOutcome.exact;
}

/// One cash hand-over: tracks the single warning for short change.
class ChangeSession {
  ChangeSession({required this.due, required this.paid}) : assert(paid > due);
  final int due, paid;
  int get change => paid - due;
  bool _warned = false;

  ChangeAttempt submit(Iterable<int> handed) {
    final sum = handed.fold(0, (a, b) => a + b);
    if (sum == change) return const ChangeAttempt(ChangeOutcome.exact, 0);
    if (sum > change) return ChangeAttempt(ChangeOutcome.over, sum - change);
    if (!_warned) {
      _warned = true;
      return ChangeAttempt(ChangeOutcome.shortWarned, change - sum);
    }
    return ChangeAttempt(ChangeOutcome.shortFinal, change - sum);
  }

  /// Net cash the till gains: what the customer paid minus what went back.
  int tillDelta(Iterable<int> handed) => paid - handed.fold(0, (a, b) => a + b);
}
