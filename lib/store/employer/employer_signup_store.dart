import 'package:flutter/foundation.dart';

import '../../services/api/api_exception.dart';
import '../../services/employer/employer_signup_service.dart';

const String _kFallbackError = 'Something went wrong. Please try again.';
final RegExp _nonDigit = RegExp(r'\D');
final RegExp _leadingZeros = RegExp(r'^0+');

/// Two-step employer signup state (web: the `steps` signup store with
/// `completed_upto`). A returning user resumes at the step after the last one
/// the backend reports as done.
class EmployerSignupStore extends ChangeNotifier {
  EmployerSignupStore(this._service, this._allSteps);

  final EmployerSignupService _service;
  final List<String> _allSteps;

  String email = '';
  String organizationName = '';
  String firstName = '';
  final List<String> completed = [];
  bool _busy = false;
  String? _error;

  bool get isBusy => _busy;
  String? get error => _error;

  bool get hasAccountStep => completed.contains(kEmployerAccountFlag);

  bool get hasDetailsStep => completed.contains(kEmployerDetailsFlag);

  /// Forgets a signup in progress (login screen mount, sign-out).
  void reset() {
    if (email.isEmpty && completed.isEmpty && !_busy && _error == null) return;
    email = '';
    organizationName = '';
    firstName = '';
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

  Future<bool> submitAccount({
    required String email,
    required String organizationName,
    required String password,
  }) => _step(kEmployerAccountFlag, () async {
    await _service.registerAccount(
      email: email,
      organizationName: organizationName,
      password: password,
    );
    this.email = email;
    this.organizationName = organizationName;
  });

  Future<bool> submitDetails({
    required String firstName,
    required String lastName,
    required String designation,
    required String industry,
    required String organizationType,
    required String website,
    required String city,
    required String country,
    required String dialCode,
    required String countryIso,
    required String phone,
  }) => _step(kEmployerDetailsFlag, () async {
    await _service.saveDetails({
      'email_id': email,
      'first_name': firstName,
      'last_name': lastName,
      'designation': designation,
      'industry': industry,
      'organization_type': organizationType,
      'website': website,
      'location': country.isEmpty ? city : '$city, $country',
      'city': city,
      'country': country,
      'city_from_dropdown': true,
      'country_code': dialCode,
      'country_iso': countryIso,
      'contact_number': phone
          .replaceAll(_nonDigit, '')
          .replaceFirst(_leadingZeros, ''),
    });
    this.firstName = firstName;
  });

  Future<bool> _step(String name, Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      if (!completed.contains(name)) completed.add(name);
      return true;
    } on ApiException catch (e) {
      _error = e.message.isEmpty ? _kFallbackError : e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
