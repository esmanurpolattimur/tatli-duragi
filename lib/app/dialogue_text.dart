import 'package:flutter/widgets.dart';

import '../domain/dialogue.dart';

/// A dialogue line in the language the game is shown in.
String say(BuildContext context, LocalizedText line) => line.of(Localizations.localeOf(context).languageCode);
