import 'package:flutter/material.dart';

import '../../app/art.dart';
import '../../app/palette.dart';
import '../../app/stage.dart';
import '../../domain/content.dart';
import '../../domain/models.dart';
import 'dessert_painter.dart';

/// Drag payloads.
class DecorDrag {
  const DecorDrag(this.id);
  final String id;
}

class BaseDrag {
  const BaseDrag(this.type);
  final DessertType type;
}

/// The dessert currently on the grill (for the bin and the fridge).
class GrillDessertDrag {
  const GrillDessertDrag();
}

const TextStyle labelStyle = TextStyle(fontSize: 18, color: Ui.ink, fontWeight: FontWeight.w600, height: 1.15);
const TextStyle hintStyle = TextStyle(fontSize: 18, color: Ui.inkSoft, fontStyle: FontStyle.italic);

class DessertView extends StatelessWidget {
  const DessertView(this.content, this.dessert, {super.key, required this.size, this.shadow = true});
  final Content content;
  final Dessert dessert;
  final double size;
  final bool shadow;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: DessertPainter(content, dessert, shadow: shadow));
}

class DecorView extends StatelessWidget {
  const DecorView(this.ingredient, {super.key, required this.size});
  final Ingredient ingredient;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _DecorIcon(ingredient));
}

class _DecorIcon extends CustomPainter {
  _DecorIcon(this.i) : super(repaint: ArtCatalog.instance.revision);
  final Ingredient i;
  @override
  void paint(Canvas canvas, Size size) => paintDecor(canvas, i, size.center(Offset.zero), size.width * .36, 0);
  @override
  bool shouldRepaint(_DecorIcon old) => old.i != i;
}

class StrokeIconView extends StatelessWidget {
  const StrokeIconView(this.ingredient, {super.key, required this.size});
  final Ingredient ingredient;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _StrokeIcon(ingredient));
}

class _StrokeIcon extends CustomPainter {
  _StrokeIcon(this.i);
  final Ingredient i;
  @override
  void paint(Canvas canvas, Size size) => paintStrokeIcon(canvas, size.width, i);
  @override
  bool shouldRepaint(_StrokeIcon old) => old.i != i;
}

/// Drag feedback drawn in the overlay, which is not scaled with the stage:
/// sized by the stage scale and centred on the finger.
Widget centredFeedback(BuildContext context, double designSize, Widget child) {
  final px = designSize * StageScale.of(context);
  return Transform.translate(
    offset: Offset(-px / 2, -px / 2),
    child: SizedBox.square(dimension: px, child: FittedBox(child: SizedBox.square(dimension: designSize, child: child))),
  );
}

/// A shelf tile: picture plus name, at least 48x48 to touch, 18 px text.
class ShelfTile extends StatelessWidget {
  const ShelfTile({super.key, required this.picture, required this.label, this.selected = false, this.onTap, this.semanticsLabel});
  final Widget picture;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: semanticsLabel ?? label,
        excludeSemantics: true,
        child: Material(
          color: selected ? Ui.selected.withValues(alpha: .45) : Ui.shelf,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: selected ? Ui.selected : Ui.cupboardEdge.withValues(alpha: .35), width: selected ? 3 : 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(child: Center(child: picture)),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: labelStyle),
                ],
              ),
            ),
          ),
        ),
      );
}

class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.label, this.onPressed, this.color = Ui.accent});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: label,
        child: Semantics(
          button: true,
          enabled: onPressed != null,
          label: label,
          excludeSemantics: true,
          child: Material(
            color: onPressed == null ? const Color(0xFFD9CFC6) : color,
            shape: const CircleBorder(),
            elevation: onPressed == null ? 0 : 3,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(dimension: 64, child: Icon(icon, size: 32, color: Colors.white)),
            ),
          ),
        ),
      );
}

class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, this.icon, this.onPressed, this.color = Ui.accent});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon, size: 26),
        label: Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: const StadiumBorder(),
        ),
      );
}

/// Door handle strip: tapping it opens or closes the panel.
class PanelHandle extends StatelessWidget {
  const PanelHandle({super.key, required this.label, required this.onTap, required this.color});
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 52,
            child: Center(
              child: Container(
                width: 18,
                height: 150,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(1, 2))],
                ),
              ),
            ),
          ),
        ),
      );
}
