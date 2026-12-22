/// Every value marked [Ö] in the design document lives here, in one place,
/// so play testing can change it without touching rule code.
/// Money is integer cents; percentages are basis points (10000 = 100 %).
abstract final class Tuning {
  // ---- Payouts (section 8.1 / 8.4) ----
  static const int tipPerfectBp = 3000;
  static const int tipGoodBp = 1000;
  static const int exactBonusCents = 250;

  /// Each consecutive perfect order after the first adds +2 % tip, up to +10 %.
  static const int streakStepBp = 200;
  static const int streakMaxBp = 1000;

  // ---- XP and friendship per result ----
  static const int xpPerfect = 100;
  static const int xpGood = 60;
  static const int xpOk = 30;
  static const int xpSpoiled = 10;

  static const int friendshipPerfect = 5;
  static const int friendshipGood = 2;
  static const int friendshipOk = 0;
  static const int friendshipSpoiled = -3;
  static const int friendshipLiked = 2;
  static const int friendshipDisliked = -2;

  // ---- Scoring penalties (section 8.4) ----
  static const int scoreStart = 100;
  static const int penaltyWrongDough = 30;
  static const int penaltyWrongCream = 30;
  static const int penaltyDecorEach = 10;
  static const int penaltyStroke = 15;
  static const int penaltyCreativeMissingWanted = 40;
  static const int penaltyCreativeBanned = 50;
  static const int penaltyWrongBoxColor = 10;

  // ---- Result thresholds ----
  static const int perfectScore = 100;
  static const double perfectPatience = .5;
  static const int goodScore = 80;
  static const double goodPatience = .3;
  static const int okScore = 50;

  // ---- Order generation (section 5.2) ----
  /// Days up to and including this one use the early mix.
  static const int earlyDaysUntil = 2;
  static const int earlyMenuPct = 60; // rest EXACT
  static const int lateMenuPct = 45;
  static const int lateExactPct = 25; // rest CREATIVE
  static const int maxBoxSpace = 3;
  static const double boxColorRequestChance = .30;

  /// Highest quantity per order by player level.
  static int maxQuantityForLevel(int level) => level >= 5 ? 3 : (level >= 3 ? 2 : 1);

  static const int exactMaxDecorKinds = 2;
  static const int exactMaxDecorEach = 2;
  static const double exactStrokeChance = .35;
  static const int creativeMaxAttempts = 50;

  // ---- Patience (section 9) ----
  static const int patienceBaseSeconds = 120;
  static const int patiencePerExtraDessertSeconds = 45;

  // ---- Payment (section 7) ----
  static const double cardShare = .40;

  /// Change granularity in cents for each difficulty.
  static const int changeStepEasy = 100;
  static const int changeStepNormal = 50;
  static const int changeStepHard = 5;

  // ---- Decorating (section 4.2), used from stage 2 ----
  static const int maxDecorPlacements = 12;
  static const double sprinkleStepPx = 8;
  static const double sprinkleJitterPx = 10;
  static const double syrupWidthPx = 9;
  static const double minStrokePx = 40;
  static const int undoDepth = 30;

  /// Desserts that fit in the fridge's boxing rack.
  static const int rackSlots = 6;

  // ---- Time (section 9) ----
  static const int secondsPerClockStep = 8;
  static const int daysPerSeason = 7;
  static const int daysPerYear = 28;

  // ---- Recipe book (section 3.4) ----
  /// The 6-dot effort gauge: one dot for the base, plus one for every
  /// [effortDecorsPerDot] decor pieces and one per sprinkle or syrup line.
  static const int effortDots = 6;
  static const int effortDecorsPerDot = 2;

  // ---- Progression (section 10) ----
  static const List<int> xpForLevel = [0, 500, 1300, 2500, 4200, 6500, 9500];
  static const int friendshipInfo = 20;
  static const int friendshipTaste = 40;
  static const int friendshipGift = 60;
  static const int friendshipStory = 80;
  static const int friendshipRecipe = 100;

  /// Section 3.4 book: the three facts open at these friendship values;
  /// likes show at [friendshipTaste], dislikes at [friendshipDislikes].
  static const List<int> infoThresholds = [20, 50, 70];
  static const int friendshipDislikes = 50;
}
