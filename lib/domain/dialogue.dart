import 'models.dart';
import 'progression.dart';

/// A line in every language the game ships (section 11). Dialogue lives in
/// `assets/data/dialogue.json`, so new lines need no code changes.
class LocalizedText {
  const LocalizedText(this.byLanguage);
  final Map<String, String> byLanguage;

  /// The line in [language]; English, then any language, when missing.
  String of(String language) => byLanguage[language] ?? byLanguage['en'] ?? byLanguage.values.first;
}

/// Everything one customer says: meeting, an opening line per order type
/// (4 each), reactions per result (3 each), five friendship scenes,
/// three facts and a gift.
class CustomerDialogue {
  const CustomerDialogue({
    required this.intro,
    required this.orderLines,
    required this.reactions,
    required this.scenes,
    required this.info,
    required this.giftName,
    required this.giftDescription,
  });

  final LocalizedText intro;
  final Map<OrderType, List<LocalizedText>> orderLines;
  final Map<OrderResult, List<LocalizedText>> reactions;
  final Map<FriendshipUnlock, LocalizedText> scenes;
  final List<LocalizedText> info;
  final LocalizedText giftName, giftDescription;

  LocalizedText orderLine(OrderType t, int variant) {
    final xs = orderLines[t]!;
    return xs[variant % xs.length];
  }

  LocalizedText reaction(OrderResult r, int variant) {
    final xs = reactions[r]!;
    return xs[variant % xs.length];
  }
}
