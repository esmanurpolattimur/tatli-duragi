import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../app/scene_look.dart';
import '../book/recipe_name_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../../state/kitchen_state.dart';
import '../../domain/recipe_book.dart';
import '../../domain/shop.dart';
import '../../state/game_state.dart';
import 'box_bench.dart';
import 'cupboard.dart';
import 'fridge.dart';
import 'grill.dart';
import 'kitchen_widgets.dart';
import '../../app/motion.dart';

/// Section 3.3: fridge on the left, grill in the middle, cupboard on the
/// right; opening or closing a door slides the middle.
class KitchenScreen extends ConsumerWidget {
  const KitchenScreen({super.key});

  static const double closedWidth = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(kitchenProvider);
    final k = ref.read(kitchenProvider.notifier);

    ref.listen(kitchenProvider.select((s) => s.noticeSeq), (_, _) {
      final n = ref.read(kitchenProvider).notice;
      if (n == null) return;
      final text = noticeText(l, n);
      if (text.isEmpty) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(text, style: const TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
          width: 520,
          duration: const Duration(milliseconds: 1600),
        ));
    });

    // Moving to the boxing rack during an order brings up the boxes.
    ref.listen(kitchenProvider.select((s) => s.fridgeTab), (_, tab) {
      if (tab == FridgeTab.boxing && ref.read(gameProvider).shop.phase == ShopPhase.cooking) {
        k.setCupboardTab(CupboardTab.boxes);
      }
    });

    final view = ref.watch(gameProvider);
    final designing = view.designing;

    Future<void> saveRecipe() async {
      final d = s.dessert;
      if (d == null) return;
      // section 4.3: the cupboard closes, then the name is asked
      if (ref.read(kitchenProvider).cupboardOpen) k.toggleCupboard();
      final game = ref.read(gameProvider.notifier);
      final name = await askRecipeName(context, l.recipeDefaultName(dessertTypeName(l, d.type), game.shop.nextRecipeNumber(d.type)));
      if (name == null || !context.mounted) return;
      if (game.saveRecipe(name) == RecipeResult.ok) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.recipeSaved(name), style: const TextStyle(fontSize: 18)), behavior: SnackBarBehavior.floating, width: 520));
      }
    }

    final slide = motion(context, 260);
    final left = s.fridgeOpen ? Fridge.openWidth : closedWidth;
    final right = s.cupboardOpen ? Cupboard.openWidth : closedWidth;

    String hint() {
      if (s.dessert == null) return '';
      if (s.strokeTool != null) return l.ingredientName(s.strokeTool!);
      if (s.selectedDecor != null) return l.ingredientName(s.selectedDecor!);
      return l.hintTapDessert;
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): k.undo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): k.redo,
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): k.redo,
      },
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _KitchenBackdrop(SceneLook.of(view.shop)))),
            AnimatedPositioned(
              duration: slide,
              curve: Curves.easeOutCubic,
              left: left,
              right: right,
              top: 0,
              bottom: 0,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  if (s.fridgeTab == FridgeTab.boxing)
                    const BoxBench()
                  else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      TrashBin(),
                      SizedBox(width: 12),
                      Grill(key: ValueKey('grill')),
                    ],
                  ),
                  SizedBox(
                    height: 40,
                    child: Center(child: Text(hint(), style: hintStyle, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RoundButton(key: const ValueKey('undo'), icon: Icons.undo_rounded, label: l.undo, onPressed: s.canUndo ? k.undo : null),
                      const SizedBox(width: 14),
                      RoundButton(key: const ValueKey('redo'), icon: Icons.redo_rounded, label: l.redo, onPressed: s.canRedo ? k.redo : null),
                      const SizedBox(width: 22),
                      if (designing)
                        PillButton(
                          key: const ValueKey('saveRecipe'),
                          label: l.saveRecipe,
                          icon: Icons.bookmark_add_rounded,
                          color: Theme2.good,
                          onPressed: s.dessert != null ? saveRecipe : null,
                        )
                      else
                        PillButton(
                          key: const ValueKey('toFridge'),
                          label: l.toFridge,
                          icon: Icons.kitchen_rounded,
                          onPressed: s.dessert != null ? k.storeToRack : null,
                        ),
                    ],
                  ),
                  ],
                ],
              ),
            ),
            AnimatedPositioned(
              duration: slide,
              curve: Curves.easeOutCubic,
              left: 0,
              top: 0,
              bottom: 0,
              width: left,
              child: const Fridge(),
            ),
            AnimatedPositioned(
              duration: slide,
              curve: Curves.easeOutCubic,
              right: 0,
              top: 0,
              bottom: 0,
              width: right,
              child: const Cupboard(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The kitchen wall in the kitchen tiles in use.
class _KitchenBackdrop extends CustomPainter {
  const _KitchenBackdrop(this.look);
  final SceneLook look;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = look.tile);
    final tile = Paint()..color = look.tileAccent;
    var row = 0;
    for (var y = 0.0; y < size.height * .62; y += 32, row++) {
      for (var x = row.isEven ? 0.0 : 32.0; x < size.width; x += 64) {
        canvas.drawRect(Rect.fromLTWH(x, y, 32, 32), tile);
      }
    }
    final top = size.height * .62;
    canvas.drawRect(Rect.fromLTWH(0, top, size.width, size.height - top), Paint()..color = Ui.counter);
    canvas.drawRect(Rect.fromLTWH(0, top, size.width, 14), Paint()..color = Ui.counterEdge);
  }

  @override
  bool shouldRepaint(_KitchenBackdrop old) => old.look != look;
}
