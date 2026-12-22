import 'package:flutter/material.dart';

/// The game is laid out on a fixed 1280x720 design stage and fitted to the
/// screen without changing its aspect ratio (section 2, rule 2).
const Size stageSize = Size(1280, 720);

class StageScale extends InheritedWidget {
  const StageScale({super.key, required this.scale, required super.child});

  /// Screen pixels per design pixel.
  final double scale;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<StageScale>()?.scale ?? 1;

  @override
  bool updateShouldNotify(StageScale old) => old.scale != scale;
}

class Stage extends StatelessWidget {
  const Stage({super.key, required this.child, this.reduceMotion = false});
  final Widget child;

  /// Section 16: turns animations off for everything on the stage.
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final scale = (c.maxWidth / stageSize.width) < (c.maxHeight / stageSize.height)
            ? c.maxWidth / stageSize.width
            : c.maxHeight / stageSize.height;
        return StageScale(
          scale: scale,
          child: Center(
            child: FittedBox(
              child: ClipRect(
                child: SizedBox.fromSize(
                  size: stageSize,
                  // Inside the stage the "screen" is the stage itself.
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(size: stageSize, disableAnimations: reduceMotion || MediaQuery.of(context).disableAnimations, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero, viewInsets: EdgeInsets.zero),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      });
}
