import 'package:flutter/material.dart';

/// Colour tokens from the "Foundations" board of the app design.
/// Never write a raw hex anywhere else; add a token here instead.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF1E75BB); // Brand blue
  static const primaryDark = Color(0xFF155E96); // links and pressed blue
  static const navy = Color(0xFF0D3A63);
  static const action = Color(
    0xFFD9441F,
  ); // Brand orange: buttons and active states
  static const actionDark = Color(0xFFB4361A);

  // Text
  static const ink = Color(0xFF10202F); // primary text
  static const heading = Color(0xFF0B1220); // large titles
  static const subtle = Color(0xFF475867); // secondary text
  static const muted = Color(0xFF66768A); // captions, meta
  static const faint = Color(0xFF7C8C9B); // placeholders

  // Surfaces
  static const white = Color(0xFFFFFFFF);
  static const bg = Color(0xFFF5F7FA); // screen background
  static const surface = Color(0xFFF1F5F9); // quiet fills, icon buttons
  static const primaryTint = Color(0xFFE8F1FA);
  static const border = Color(0xFFE3E9EF);
  static const borderStrong = Color(0xFFD3DDE7);

  // Status
  static const success = Color(0xFF1F7A45);
  static const successTint = Color(0xFFE4F5EA);
  static const error = Color(0xFFB4361A);
  static const errorTint = Color(0xFFFBE9E4);
  static const warning = Color(0xFFB35C00);
  static const warningTint = Color(0xFFFFF3DC);

  static const violet = Color(0xFF5B3FB8); // empty-state accent
  static const violetTint = Color(0xFFEFEBFB);

  // Overlays
  static const scrim = Color(0x990B1220);
  static const onActionSoft = Color(
    0x2EFFFFFF,
  ); // white 18% on the action button
}
