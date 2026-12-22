import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/game_screen.dart';
import '../features/tutorial/tutorial_overlay.dart';
import '../l10n/app_localizations.dart';
import '../state/settings.dart';
import 'palette.dart';
import 'sound_director.dart';
import 'stage.dart';

class TatliDuragiApp extends ConsumerStatefulWidget {
  const TatliDuragiApp({super.key, this.locale});

  /// Fixed language (tests); otherwise the menu's language setting.
  final Locale? locale;

  @override
  ConsumerState<TatliDuragiApp> createState() => _TatliDuragiAppState();
}

class _TatliDuragiAppState extends ConsumerState<TatliDuragiApp> {
  /// Everything the tutorial may point at lives under this key.
  final GlobalKey _game = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      locale: widget.locale ?? Locale(settings.language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Ui.accent), useMaterial3: true),
      // The whole navigator lives on the stage, so dialogs, the book,
      // snackbars and drag previews scale with the game. The tutorial sits
      // above all of it.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFF3B2A22),
        child: Stage(
          reduceMotion: settings.reduceMotion,
          child: SoundDirector(
            child: Stack(
              children: [
                KeyedSubtree(key: _game, child: child!),
                Positioned.fill(child: TutorialOverlay(root: _game)),
              ],
            ),
          ),
        ),
      ),
      home: const Scaffold(body: GameScreen()),
    );
  }
}
