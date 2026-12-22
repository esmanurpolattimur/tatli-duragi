/// Rules marked [G] in the design document (seen in the reference demo).
/// Do not change these: they are verified by the examples in section 8.2.
abstract final class Rules {
  /// price = cost x 2
  static const int priceMultiplier = 2;

  /// Quality bonus on a perfect order: 25 % of price.
  static const int qualityBonusBp = 2500;

  /// Highest player level.
  static const int maxLevel = 7;

  /// Friendship runs from 0 to 100.
  static const int friendshipMax = 100;

  /// Section 4.3: a recipe name has at most 40 characters.
  static const int recipeNameMax = 40;

  /// Shop opens at 08:00 and closes at 20:00; the clock moves in 10 minute steps.
  static const int openMinute = 8 * 60;
  static const int closeMinute = 20 * 60;
  static const int minutesPerStep = 10;

  /// Patience bar threshold marks (about 50 % and 30 %).
  static const double patienceMarkHigh = .5;
  static const double patienceMarkLow = .3;

  /// Box sizes are 1x1, 2x1 and 3x1, so the largest box holds 3 spaces.
  static const List<int> boxSizes = [1, 2, 3];
  static int get largestBox => boxSizes.last;
}
