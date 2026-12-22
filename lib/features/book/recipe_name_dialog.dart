import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../domain/rules.dart';
import '../../l10n/app_localizations.dart';
import '../kitchen/kitchen_widgets.dart';

/// Section 4.3: asks for a recipe name (at most 40 characters).
/// Returns the trimmed name, or null when cancelled.
Future<String?> askRecipeName(BuildContext context, String initial) => showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial),
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.initial);
  final String initial;
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c = TextEditingController(text: widget.initial)..selection = TextSelection(baseOffset: 0, extentOffset: widget.initial.length);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _c.text.trim();
    if (name.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).recipeNameEmpty);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      backgroundColor: Theme2.cream,
      title: Text(l.recipeNameTitle, style: labelStyle.copyWith(fontSize: 24, color: Theme2.navy)),
      content: SizedBox(
        width: 420,
        child: TextField(
          key: const ValueKey('recipeNameField'),
          controller: _c,
          autofocus: true,
          maxLength: Rules.recipeNameMax,
          style: const TextStyle(fontSize: 20),
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(errorText: _error, filled: true, fillColor: Colors.white, border: const OutlineInputBorder()),
        ),
      ),
      actions: [
        TextButton(key: const ValueKey('recipeNameCancel'), onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel, style: labelStyle)),
        PillButton(key: const ValueKey('recipeNameSave'), label: l.save, color: Theme2.good, onPressed: _submit),
      ],
    );
  }
}
