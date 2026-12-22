import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/change.dart';
import 'package:tatli_duragi/domain/models.dart';

void main() {
  group('customer payment per difficulty', () {
    final rng = Random(42);
    for (final d in ChangeDifficulty.values) {
      test('$d: change is positive and a multiple of ${changeStep(d)} cents', () {
        for (var i = 0; i < 5000; i++) {
          final due = 10 * (1 + rng.nextInt(1000)); // 0,10 .. 100,00 in 10 cent steps
          final paid = customerPayment(due, d, rng);
          expect(paid, greaterThan(due));
          expect((paid - due) % changeStep(d), 0, reason: 'due $due paid $paid');
          expect(paid % 5, 0);
          expect(makeChange(paid - due).fold(0, (a, b) => a + b), paid - due);
        }
      });
    }

    test('only easy and auto show the amount', () {
      expect(showsChangeAmount(ChangeDifficulty.easy), isTrue);
      expect(showsChangeAmount(ChangeDifficulty.auto), isTrue);
      expect(showsChangeAmount(ChangeDifficulty.normal), isFalse);
      expect(showsChangeAmount(ChangeDifficulty.hard), isFalse);
    });

    test('easy change is a whole number, normal 0,50, hard 0,05', () {
      expect(changeStep(ChangeDifficulty.easy), 100);
      expect(changeStep(ChangeDifficulty.normal), 50);
      expect(changeStep(ChangeDifficulty.hard), 5);
    });

    test('prefers natural amounts when they work', () {
      // 8,00 due, normal: the customer hands 9,00, 10,00 or 20,00
      final paid = customerPayment(800, ChangeDifficulty.normal, Random(1));
      expect([900, 1000, 2000], contains(paid)); // 9,00 10,00 or 20,00
    });
  });

  group('change session', () {
    test('exact change', () {
      final s = ChangeSession(due: 1645, paid: 2000);
      final a = s.submit([200, 100, 50, 5]);
      expect(a.outcome, ChangeOutcome.exact);
      expect(a.correct, isTrue);
      expect(s.tillDelta([200, 100, 50, 5]), 1645);
    });

    test('short change warns once, then allows a fix', () {
      final s = ChangeSession(due: 1645, paid: 2000);
      final first = s.submit([200, 100]);
      expect(first.outcome, ChangeOutcome.shortWarned);
      expect(first.difference, 55);
      expect(first.isFinal, isFalse);
      expect(s.submit([200, 100, 50, 5]).outcome, ChangeOutcome.exact);
    });

    test('short again after the warning is final and wrong', () {
      final s = ChangeSession(due: 1645, paid: 2000);
      s.submit([200]);
      final second = s.submit([200, 100]);
      expect(second.outcome, ChangeOutcome.shortFinal);
      expect(second.correct, isFalse);
    });

    test('over-paying is final; the extra leaves the till', () {
      final s = ChangeSession(due: 1645, paid: 2000);
      final a = s.submit([500]);
      expect(a.outcome, ChangeOutcome.over);
      expect(a.difference, 145);
      expect(s.tillDelta([500]), 1500);
    });

    test('auto change uses the fewest pieces', () {
      expect(makeChange(355), [200, 100, 50, 5]);
      expect(makeChange(1890), [1000, 500, 200, 100, 50, 25, 10, 5]);
    });
  });

  test('cash/card split is about 60/40', () {
    final rng = Random(7);
    var card = 0;
    for (var i = 0; i < 20000; i++) {
      if (pickPaymentMethod(rng) == PaymentMethod.card) card++;
    }
    expect(card / 20000, closeTo(.40, .02));
  });
}
