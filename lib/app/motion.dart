import 'package:flutter/widgets.dart';

/// An animation length, or none when "Hareketi azalt" is on (section 16).
Duration motion(BuildContext context, int milliseconds) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : Duration(milliseconds: milliseconds);
