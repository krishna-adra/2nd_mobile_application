import 'package:flutter/material.dart';

import 'toast.dart';

const String kFormErrorsMessage = 'Please fix the highlighted fields';
const Duration _kScrollDuration = Duration(milliseconds: 250);

/// Tells the user a submit was blocked by validation and scrolls the form to
/// where the errors are (the top, or the end when [errorsAtEnd], e.g. a billing
/// card below the plan options), so errors out of sight are not mistaken for a
/// button that does nothing.
void showFormErrors(
  BuildContext context,
  ScrollController controller, {
  bool errorsAtEnd = false,
}) {
  showToast(context, kFormErrorsMessage);
  if (!controller.hasClients) return;
  final target = errorsAtEnd ? controller.position.maxScrollExtent : 0.0;
  controller.animateTo(
    target,
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kScrollDuration,
    curve: Curves.easeOut,
  );
}
