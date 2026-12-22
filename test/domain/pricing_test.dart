import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/pricing.dart';
import 'package:tatli_duragi/domain/scoring.dart';

import '../helpers.dart';

/// Section 8.2 validation examples. These must pass before anything else.
void main() {
  final content = loadContent();
  final pricing = Pricing(content);
  final scoring = Scoring(content);

  test('Klasik Ekler: 2,00 + 2,00 -> maliyet 4,00, fiyat 8,00, kâr 6,00', () {
    const d = Dessert(type: DessertType.eclair, doughId: 'eclair_dough_vanilla', creamId: 'eclair_glaze_dark');
    expect(pricing.cost(d), 400);
    expect(pricing.price(d), 800);
    expect(pricing.bookProfit(d), 600);
  });

  test('Klasik Cupcake: 1,50 + 1,50 -> maliyet 3,00, fiyat 6,00, kâr 4,50', () {
    const d = Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_vanilla', creamId: 'cupcake_cream_vanilla');
    expect(pricing.cost(d), 300);
    expect(pricing.price(d), 600);
    expect(pricing.bookProfit(d), 450);
  });

  test('Ekler, yaban mersinli krema, kiraz: 2,00 + 2,40 + 0,50 -> 4,90 / 9,80 / 7,35', () {
    const d = Dessert(
      type: DessertType.eclair,
      doughId: 'eclair_dough_vanilla',
      creamId: 'eclair_cream_blueberry',
      decors: [PlacedDecor(id: 'decor_cherry', x: .5, y: .3)],
    );
    expect(pricing.cost(d), 490);
    expect(pricing.price(d), 980);
    expect(pricing.bookProfit(d), 735);
  });

  test('Kusursuz EXACT, fiyat 9,00 -> 9,00 + 2,70 + 2,25 + 2,50 = 16,45', () {
    // 2,00 + 2,00 + 0,50 = 4,50 cost -> 9,00 price.
    const target = Dessert(
      type: DessertType.eclair,
      doughId: 'eclair_dough_vanilla',
      creamId: 'eclair_glaze_white',
      decors: [PlacedDecor(id: 'decor_cherry', x: .5, y: .3)],
    );
    expect(pricing.price(target), 900);
    // Decor placed somewhere else: position must not matter for EXACT.
    const made = Dessert(
      type: DessertType.eclair,
      doughId: 'eclair_dough_vanilla',
      creamId: 'eclair_glaze_white',
      decors: [PlacedDecor(id: 'decor_cherry', x: .1, y: .9, rotation: 1.2)],
    );
    final order = Order(
      customerId: 'kerem',
      type: OrderType.exact,
      lines: const [OrderLine(type: DessertType.eclair, quantity: 1, target: target)],
      boxColor: null,
      patienceSeconds: 120,
    );
    final e = scoring.evaluate(order: order, delivered: [made], boxColor: 'pink', patienceLeft: .9, streakBefore: 0);
    expect(e.result, OrderResult.perfect);
    expect(e.due, 900);
    expect(e.tip(changeCorrect: true), 270);
    expect(e.qualityBonus, 225);
    expect(e.exactBonus, 250);
    expect(e.income(changeCorrect: true), 1645);
  });
}
