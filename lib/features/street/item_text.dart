import '../../domain/market.dart';
import '../../l10n/app_localizations.dart';

String itemName(AppLocalizations l, ItemKind kind, String id) => switch (kind) {
      ItemKind.ingredient => l.ingredientName(id),
      ItemKind.box => l.boxItemName(l.boxColorName(id)),
      ItemKind.furniture => l.furnitureName(id),
    };
