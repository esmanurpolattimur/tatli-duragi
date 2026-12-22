import 'dart:convert';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tatli_duragi/data/save_codec.dart';
import 'package:tatli_duragi/data/save_store.dart';
import 'package:tatli_duragi/domain/boxing.dart';
import 'package:tatli_duragi/domain/calendar.dart';
import 'package:tatli_duragi/domain/change.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/rules.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/domain/shop.dart';
import 'package:tatli_duragi/domain/tuning.dart';

import '../helpers.dart';

/// Stage 4: day clock, day summary, saving and the save code (sections 9, 13).
void main() {
  final content = loadContent();

  /// Serves the waiting customer perfectly by card.
  void servePerfect(Shop s) {
    final gen = OrderGenerator(content, Random(0));
    final o = s.order!;
    s.accept();
    final ds = <Dessert>[
      for (final l in o.lines)
        for (var q = 0; q < l.quantity; q++) l.target ?? gen.creativeSolution(s.ownedIngredients, l)!,
    ];
    s.chooseBox(o.boxColor ?? 'pink', boxSizeFor(ds.fold(0, (a, d) => a + content.spaceOf(d.type))));
    for (final d in ds) {
      s.putInBox(d);
    }
    s.closeBox();
    s.handOver(forceMethod: PaymentMethod.card);
    s.tapCard();
    s.farewell();
  }

  SaveData sample() {
    final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(3))..open();
    for (var i = 0; i < 4; i++) {
      s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu);
      servePerfect(s);
    }
    s.tick(Tuning.secondsPerClockStep * 80.0);
    expect(s.endDay(), isNotNull);
    return s.toSave();
  }

  group('clock (section 9)', () {
    test('08:00 to 20:00 in 10-minute steps, one step every 8 seconds', () {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1));
      expect(s.clock.hhmm, '08:00');
      s.tick(30);
      expect(s.clock.hhmm, '08:00', reason: 'time stands still before the shop opens');
      s.open();
      s.tick(7.9);
      expect(s.clock.hhmm, '08:00');
      s.tick(0.1);
      expect(s.clock.hhmm, '08:10');
      s.tick(8.0 * 5);
      expect(s.clock.hhmm, '09:00');
      s.tick(10000);
      expect(s.clock.hhmm, '20:00', reason: 'the clock stops at closing');
      expect(GameClock.stepsPerDay * Tuning.secondsPerClockStep, 576, reason: 'a day is about 10 minutes');
    });

    test('the clock is frozen with patience while the menu is open', () {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))..open();
      s.tick(80, frozen: true);
      expect(s.clock.hhmm, '08:00');
    });

    test('after 20:00 nobody new comes; the current order is finished, then the day can end', () {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))..open();
      s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu);
      s.accept();
      s.tick(Tuning.secondsPerClockStep * 72.0);
      expect(s.clock.minute, Rules.closeMinute);
      expect(s.phase, ShopPhase.cooking, reason: 'the order in hand goes on');
      expect(s.canEndDay, isFalse);
      final before = s.patienceElapsed;
      s.tick(5);
      expect(s.patienceElapsed, before + 5, reason: 'patience still runs after closing');
      // finish it
      final gen = OrderGenerator(content, Random(0));
      final o = s.order!;
      final ds = [
        for (final l in o.lines)
          for (var q = 0; q < l.quantity; q++) l.target ?? gen.creativeSolution(s.ownedIngredients, l)!,
      ];
      s.chooseBox(o.boxColor ?? 'pink', boxSizeFor(ds.fold(0, (a, d) => a + content.spaceOf(d.type))));
      ds.forEach(s.putInBox);
      s.closeBox();
      s.handOver(forceMethod: PaymentMethod.card);
      s.tapCard();
      s.farewell();
      expect(s.canEndDay, isTrue);
      expect(() => s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu), throwsStateError);
    });

    test('the day cannot end while the shop still takes customers', () {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))..open();
      expect(s.endDay(), isNull);
      expect(s.day, 1);
    });

    test('season and year: 7-day seasons, 28-day years', () {
      expect(const GameClock(day: 1).season, 0);
      expect(const GameClock(day: 8).season, 1);
      expect(const GameClock(day: 8).dayOfSeason, 1);
      expect(const GameClock(day: 28).season, 3);
      expect(const GameClock(day: 29).year, 2);
    });
  });

  group('day summary', () {
    test('adds up the day and pays ingredient costs once at the end', () {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(3))..open();
      final startMoney = s.money;
      var received = 0, tips = 0, xp = 0;
      for (var i = 0; i < 3; i++) {
        s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu);
        servePerfect(s);
        final st = s.settlement!;
        received += st.received;
        tips += st.total - st.received;
        xp += s.evaluation!.xp;
      }
      final cost = s.ingredientCostToday;
      expect(cost, greaterThan(0));
      expect(s.money, startMoney + received + tips, reason: 'costs are not paid during the day');
      s.tick(10000);
      final sum = s.endDay()!;
      expect(sum.day, 1);
      expect(sum.customers, 3);
      expect(sum.results[OrderResult.perfect], 3);
      expect(sum.sales, received);
      expect(sum.tipsAndBonuses, tips);
      expect(sum.ingredientCost, cost);
      expect(sum.net, received + tips - cost);
      expect(sum.xp, xp);
      expect(sum.longestStreak, 3);
      expect(s.money, startMoney + sum.net);
      expect(s.day, 2);
      expect(s.clock.hhmm, '08:00');
      expect(s.phase, ShopPhase.closed);
      expect(s.ingredientCostToday, 0);
    });
  });

  group('save code (section 13)', () {
    test('round trip keeps every piece of progress', () {
      final save = sample();
      final code = SaveCodec.encode(save);
      expect(code, startsWith('TD1.'));
      expect(RegExp(r'^TD1\.[A-Za-z0-9_-]+\.[0-9a-f]{8}$').hasMatch(code), isTrue, reason: code);
      final back = SaveCodec.decode(code, content);
      expect(jsonEncode(back.toJson()), jsonEncode(save.toJson()));
      expect(back.day, 2);
    });

    test('a shop rebuilt from the code continues exactly where it was', () {
      final save = sample();
      final a = Shop.fromSave(content, save, rng: Random(1));
      final b = Shop.fromSave(content, SaveCodec.decode(SaveCodec.encode(save), content), rng: Random(1));
      expect(b.money, a.money);
      expect(b.xp, a.xp);
      expect(b.day, a.day);
      expect(b.streak, a.streak);
      expect(b.friendship, a.friendship);
      expect(b.ownedBoxes, a.ownedBoxes);
      expect(b.ownedIngredients, a.ownedIngredients);
      expect(jsonEncode([for (final r in b.menu) r.dessert.toJson()]), jsonEncode([for (final r in a.menu) r.dessert.toJson()]));
    });

    test('pasted with spaces and line breaks still works', () {
      final code = SaveCodec.encode(sample());
      final messy = '  ${code.substring(0, 20)}\n${code.substring(20)} \n';
      expect(SaveCodec.decode(messy, content).day, 2);
    });

    test('broken codes are refused with a reason', () {
      final code = SaveCodec.encode(sample());
      SaveCodeError err(String c) {
        try {
          SaveCodec.decode(c, content);
        } on SaveCodeException catch (e) {
          return e.error;
        }
        fail('accepted a broken code: $c');
      }

      expect(err(''), SaveCodeError.empty);
      expect(err('XX1.${code.substring(4)}'), SaveCodeError.prefix);
      expect(err('TD1.abc'), SaveCodeError.shape);
      // one character changed in the middle of the data
      final mid = code.length ~/ 2;
      final flipped = code.replaceRange(mid, mid + 1, code[mid] == 'A' ? 'B' : 'A');
      expect(err(flipped), anyOf(SaveCodeError.encoding, SaveCodeError.checksum));
      // checksum digit changed
      final last = code[code.length - 1] == '0' ? '1' : '0';
      expect(err(code.replaceRange(code.length - 1, null, last)), SaveCodeError.checksum);
      // cut short
      expect(err(code.substring(0, code.length - 30) + code.substring(code.length - 9)), anyOf(SaveCodeError.encoding, SaveCodeError.checksum));
    });

    String codeFor(Map<String, Object?> json) {
      final bytes = utf8.encode(jsonEncode(json));
      return 'TD1.${base64Url.encode(const GZipEncoder().encodeBytes(bytes)).replaceAll('=', '')}.${getCrc32(bytes).toRadixString(16).padLeft(8, '0')}';
    }

    test('a well-formed code with impossible game data is refused', () {
      final good = sample().toJson();
      for (final bad in [
        {...good, 'ingredients': ['dragon_scale']},
        {...good, 'day': 0},
        {...good, 'saveVersion': 99},
        {...good, 'money': 'lots'},
        {...good, 'menu': <Object>[]},
      ]) {
        expect(() => SaveCodec.decode(codeFor(bad), content), throwsA(isA<SaveCodeException>().having((e) => e.error, 'error', SaveCodeError.content)));
      }
    });

    test('older saves without the newer counters still load (migration)', () {
      final json = sample().toJson()..remove('served')..remove('bestStreak');
      final back = SaveCodec.decode(codeFor(json), content);
      expect(back.customersServed, 0);
      expect(back.day, 2);
    });

    test('language and sound never go into the code', () {
      final keys = sample().toJson().keys.toSet();
      expect(keys.intersection({'language', 'locale', 'sound', 'music', 'volume'}), isEmpty);
      expect(keys, contains('saveVersion'));
    });
  });

  group('device save', () {
    test('saved at day end, loaded back; a broken code leaves it as it was', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await SaveStore.open();
      expect(store.load(content), isNull);
      final save = sample();
      await store.save(save);
      final stored = jsonEncode(store.load(content)!.toJson());
      expect(stored, jsonEncode(save.toJson()));
      expect(() => SaveCodec.decode('TD1.bozuk.00000000', content), throwsA(isA<SaveCodeException>()));
      expect(jsonEncode(store.load(content)!.toJson()), stored);
    });

    test('the change setting is a preference, kept apart from the save', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await SaveStore.open();
      expect(store.changeDifficulty, ChangeDifficulty.normal);
      await store.setChangeDifficulty(ChangeDifficulty.hard);
      expect(store.changeDifficulty, ChangeDifficulty.hard);
      expect(sample().toJson().containsKey('difficulty'), isFalse);
    });
  });
}
