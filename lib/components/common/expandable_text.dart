import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_text.dart';
import '../../utils/html_text.dart';

const int kDefaultCollapsedLines = 3;
const Duration _kAnimation = Duration(milliseconds: 200);
const double _kToggleHeight = 44;
final RegExp _markup = RegExp(r'<\s*/?\s*[a-zA-Z][^>]*>|&[a-zA-Z#0-9]+;');

/// Text collapsed to [collapsedLines] with a "Read more" / "Read less"
/// toggle. The toggle only appears when the text really overflows at the
/// current width. Text that carries HTML (tags or entities) is flattened to
/// plain text first; it is never rendered as markup.
class ExpandableText extends StatefulWidget {
  const ExpandableText(
    this.text, {
    super.key,
    this.collapsedLines = kDefaultCollapsedLines,
    this.style,
    this.moreLabel = 'Read more',
    this.lessLabel = 'Read less',
  });

  final String text;
  final int collapsedLines;
  final TextStyle? style;
  final String moreLabel;
  final String lessLabel;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _expanded = false;

  /// The plain text of [ExpandableText.text], parsed once per text.
  String? _source;
  String _plainText = '';

  /// The last measurement and what it was measured for: a rebuild with the
  /// same text, width and style (a toggle, a parent rebuild) reuses it.
  ({String text, TextStyle style, double width, TextScaler scaler, int lines})?
  _measuredFor;
  bool _didOverflow = false;

  String get _plain {
    if (_source != widget.text) {
      _source = widget.text;
      _plainText = _markup.hasMatch(widget.text)
          ? htmlToPlainText(widget.text)
          : widget.text.trim();
    }
    return _plainText;
  }

  bool _overflows(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final key = (
      text: text,
      style: style,
      width: width,
      scaler: scaler,
      lines: widget.collapsedLines,
    );
    if (_measuredFor == key) return _didOverflow;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: widget.collapsedLines,
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout(maxWidth: width);
    _didOverflow = painter.didExceedMaxLines;
    _measuredFor = key;
    painter.dispose();
    return _didOverflow;
  }

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final text = _plain;
    if (text.isEmpty) return const SizedBox.shrink();
    final style = widget.style ?? AppText.bodyMedium.copyWith(height: 1.55);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kAnimation;

    return LayoutBuilder(
      builder: (context, constraints) {
        final overflows = _overflows(
          context,
          text,
          style,
          constraints.maxWidth,
        );
        final collapsed = overflows && !_expanded;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: duration,
              alignment: Alignment.topCenter,
              curve: Curves.easeOut,
              child: Text(
                text,
                style: style,
                maxLines: collapsed ? widget.collapsedLines : null,
                overflow: collapsed ? TextOverflow.ellipsis : TextOverflow.clip,
              ),
            ),
            if (overflows)
              Semantics(
                button: true,
                expanded: _expanded,
                child: InkWell(
                  onTap: _toggle,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: _kToggleHeight,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _expanded ? widget.lessLabel : widget.moreLabel,
                        style: AppText.labelLarge.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
