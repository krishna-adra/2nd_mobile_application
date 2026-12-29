import 'package:flutter/rendering.dart';

import '../../../json/professional/tour_json.dart';
import 'tour_keys.dart';

const Duration _kDefaultTimeout = Duration(seconds: 3);

/// Longest wait of [waitForAvailableTourSteps] (web: 5 seconds).
const Duration kAvailableStepsTimeout = Duration(seconds: 5);
const Duration _kPollInterval = Duration(milliseconds: 50);

bool _isLaidOut(TourStep step) {
  final key = TourKeys.byId(step.target);
  if (key == null) return step.target == kTourBodyTarget;
  final box = key.currentContext?.findRenderObject();
  return box is RenderBox && box.attached && box.hasSize;
}

/// Resolves true once every step's target is laid out, or false after
/// [timeout] (web `waitForTargets`, which gives up after 3 seconds).
Future<bool> waitForTourTargets(
  List<TourStep> steps, {
  Duration timeout = _kDefaultTimeout,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!steps.every(_isLaidOut)) {
    if (DateTime.now().isAfter(deadline)) return false;
    await Future<void>.delayed(_kPollInterval);
  }
  return true;
}

/// Waits up to [timeout] for the targets, then returns only the steps whose
/// target is laid out, so a tour runs on the steps that exist (a Free employer
/// has no Assisted search target, say). Empty when none showed up.
Future<List<TourStep>> waitForAvailableTourSteps(
  List<TourStep> steps, {
  Duration timeout = kAvailableStepsTimeout,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!steps.every(_isLaidOut) && !DateTime.now().isAfter(deadline)) {
    await Future<void>.delayed(_kPollInterval);
  }
  return steps.where(_isLaidOut).toList();
}
