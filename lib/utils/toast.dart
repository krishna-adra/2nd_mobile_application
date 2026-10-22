import 'package:flutter/material.dart';

/// Floating snackbar, the Flutter counterpart to the web's `show_toast`.
void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
