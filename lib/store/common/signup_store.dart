import 'package:flutter/foundation.dart';

import '../../models/common/picked_document.dart';
import '../../services/api/api_exception.dart';
import '../../services/auth/auth_service.dart';

/// Three-step professional signup state (web: the `steps` auth store with
/// `completed_upto`). A returning user resumes at the step after the last
/// completed one.
class SignupStore extends ChangeNotifier {
  SignupStore(this._auth, this._allSteps);

  final AuthService _auth;
  final List<String> _allSteps;

  String email = '';
  final List<String> completed = [];
  bool _busy = false;
  String? _error;

  bool get isBusy => _busy;
  String? get error => _error;

  /// Forgets a signup in progress (login screen mount, sign-out).
  void reset() {
    if (email.isEmpty && completed.isEmpty && !_busy && _error == null) return;
    email = '';
    completed.clear();
    _busy = false;
    _error = null;
    notifyListeners();
  }

  /// Marks every step up to and including [status] as done (login resume).
  void resumeFrom(String email, String status) {
    this.email = email;
    final index = _allSteps.indexOf(status);
    completed
      ..clear()
      ..addAll(index < 0 ? const [] : _allSteps.sublist(0, index + 1));
    notifyListeners();
  }

  /// Name of the step the user should see next, or null when all are done.
  String? get nextStep {
    final index = completed.isEmpty ? -1 : _allSteps.indexOf(completed.last);
    return index + 1 < _allSteps.length ? _allSteps[index + 1] : null;
  }

  Future<bool> submitAccount({
    required String email,
    required String password,
    required bool searchAuthorization,
  }) => _step('new_user_signup', () {
    this.email = email;
    return _auth.registerAccount(
      email: email,
      password: password,
      searchAuthorization: searchAuthorization,
    );
  });

  Future<bool> submitAboutYou(Map<String, dynamic> details) => _step(
    'about_you',
    () => _auth.saveAboutYou({...details, 'email_id': email}),
  );

  Future<bool> submitCareerStory(
    Map<String, dynamic> story, {
    PickedDocument? resume,
  }) => _step(
    'your_career_story',
    () => _auth.saveCareerStory({...story, 'email_id': email}, file: resume),
  );

  /// Deletes a resume already saved on the server for this signup (web:
  /// `handle_delete_your_career_story_resume`). A resume only picked on the
  /// device is dropped locally and needs no call. Returns whether it worked.
  Future<bool> deleteSavedResume(String file) async {
    if (email.isEmpty || file.isEmpty) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await _auth.deleteSignupResume(email: email, file: file);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> _step(String name, Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      if (!completed.contains(name)) completed.add(name);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
