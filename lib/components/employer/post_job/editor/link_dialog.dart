import 'package:flutter/material.dart';

import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../../utils/job_html_codec.dart';

const String _kInvalidLink =
    'Enter a valid web address, like https://example.com';
const String _kHttps = 'https://';
final RegExp _hasScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');

/// What the link dialog decided: a new address, or removing the link.
typedef LinkChoice = ({String? href, bool remove});

/// Adds a scheme to a bare address ("example.com" becomes https), then keeps
/// it only when it is a safe web or mail link.
String? normalizeLink(String input) {
  final text = input.trim();
  if (text.isEmpty) return null;
  final candidate = _hasScheme.hasMatch(text) ? text : '$_kHttps$text';
  return isSafeLink(candidate) ? candidate : null;
}

/// Asks for the address of the selected text. Resolves to null when cancelled.
Future<LinkChoice?> showLinkDialog(BuildContext context, {String? current}) {
  return showDialog<LinkChoice>(
    context: context,
    builder: (_) => _LinkDialog(current: current),
  );
}

class _LinkDialog extends StatefulWidget {
  const _LinkDialog({this.current});

  final String? current;

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.current ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final href = normalizeLink(_controller.text);
    if (href == null) {
      setState(() => _error = _kInvalidLink);
      return;
    }
    Navigator.pop(context, (href: href, remove: false));
  }

  void _remove() => Navigator.pop(context, (href: null, remove: true));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a link', style: AppText.titleMedium),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _apply(),
        decoration: InputDecoration(
          labelText: 'Web address',
          hintText: 'https://',
          errorText: _error,
        ),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: _remove,
            child: Text(
              'Remove link',
              style: AppText.labelLarge.copyWith(color: AppColors.error),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: AppText.labelLarge),
        ),
        TextButton(
          onPressed: _apply,
          child: Text(
            'Add',
            style: AppText.labelLarge.copyWith(color: AppColors.primaryDark),
          ),
        ),
      ],
    );
  }
}
