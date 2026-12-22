import 'rules.dart';
import 'tuning.dart';

/// Section 10: levels 1-7 from total XP.
int levelForXp(int xp) {
  var level = 1;
  for (var i = 0; i < Tuning.xpForLevel.length && i < Rules.maxLevel; i++) {
    if (xp >= Tuning.xpForLevel[i]) level = i + 1;
  }
  return level;
}

/// XP still needed for the next level, or null at the top level.
int? xpToNextLevel(int xp) {
  final l = levelForXp(xp);
  if (l >= Rules.maxLevel || l >= Tuning.xpForLevel.length) return null;
  return Tuning.xpForLevel[l] - xp;
}

/// Friendship is kept between 0 and 100.
int applyFriendship(int current, int delta) => (current + delta).clamp(0, Rules.friendshipMax);

enum FriendshipUnlock { info, taste, gift, story, recipe }

const Map<FriendshipUnlock, int> friendshipThresholds = {
  FriendshipUnlock.info: Tuning.friendshipInfo,
  FriendshipUnlock.taste: Tuning.friendshipTaste,
  FriendshipUnlock.gift: Tuning.friendshipGift,
  FriendshipUnlock.story: Tuning.friendshipStory,
  FriendshipUnlock.recipe: Tuning.friendshipRecipe,
};

/// Unlocks newly reached when friendship goes from [before] to [after].
List<FriendshipUnlock> newUnlocks(int before, int after) => [
      for (final e in friendshipThresholds.entries)
        if (before < e.value && after >= e.value) e.key,
    ];
