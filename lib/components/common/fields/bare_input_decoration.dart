import 'package:flutter/material.dart';

/// Decoration for a text input that sits inside a frame ([FieldFrame], a pill
/// or a card) which already draws the border. Every border state is none so
/// the theme's focused/enabled outline never shows a second box inside the
/// frame; there is no fill and no extra padding.
InputDecoration bareInputDecoration({String? hintText, TextStyle? hintStyle}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: hintStyle,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    isCollapsed: true,
    contentPadding: EdgeInsets.zero,
  );
}
