import 'package:flutter/foundation.dart';

import '../../models/employer/employer_checkout_details.dart';
import '../../models/employer/employer_checkout_handoff.dart';
import '../../models/employer/employer_checkout_quote.dart';
import '../../models/employer/employer_currency.dart';
import '../../models/employer/employer_plan_rules.dart';
import '../../models/employer/employer_plan_status.dart';
import '../../models/employer/payment_args.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_pricing_service.dart';
import '../../validate/common/validators.dart';
import '../../validate/employer/employer_payment_validator.dart';

const String _kExpress = 'Express';
const String _kExpressBackendName = 'Basic';
const String _kFreeToExpressName = 'Free To Basic';
const String _kRazorpay = 'razorpay';
const String _kFallbackError = 'Something went wrong. Please try again.';

/// Checkout page state: the billing form, the plan options (years, assisted
/// search) and the payment summary computed from them.
class EmployerCheckoutStore extends ChangeNotifier {
  EmployerCheckoutStore(this._service);

  final EmployerPricingService _service;

  String _plan = '';
  EmployerPlanStatus _status = const EmployerPlanStatus();
  EmployerPlanRules? _rules;
  EmployerCheckoutDetails _details = const EmployerCheckoutDetails();
  int _years = 1;
  int _assistedJobs = 0;
  bool _isAssistedAdded = false;
  bool _loading = false;
  bool _submitting = false;
  String? _error;
  String? _loadError;
  FormErrors _errors = const {};

  String get plan => _plan;
  EmployerPlanRules? get rules => _rules;
  EmployerCheckoutDetails get details => _details;
  int get years => _years;
  int get assistedJobs => _assistedJobs;
  bool get isAssistedAdded => _isAssistedAdded;
  bool get isLoading => _loading;
  bool get isSubmitting => _submitting;
  String? get error => _error;

  /// Why the saved billing details could not be loaded, if they could not.
  String? get loadError => _loadError;
  FormErrors get errors => _errors;
  EmployerCurrency get currency => _status.currency;

  EmployerCheckoutQuote? get quote {
    final rules = _rules;
    return rules == null
        ? null
        : EmployerCheckoutQuote.compute(
            rules,
            years: _years,
            assistedJobs: _assistedJobs,
          );
  }

  /// Whether the employer is moving from the Free plan to Express.
  bool get isFreeToExpress => _status.isFreePlan && _plan == _kExpress;

  /// Plan name the backend expects: Express is `Basic`, and Free to Express is
  /// `Free To Basic` (web `buildCheckoutPayload`).
  String get backendPlanName => isFreeToExpress
      ? _kFreeToExpressName
      : _plan == _kExpress
      ? _kExpressBackendName
      : _plan;

  /// The plan, amount and period of the order, for the payment result screens.
  PaymentSummaryInfo get paymentSummary {
    final order = quote;
    final isOneTime = !(_rules?.isDurationEligible ?? false);
    return PaymentSummaryInfo(
      plan: _plan,
      amount: order == null ? '' : currency.format(order.total),
      billingPeriod: isOneTime
          ? 'One time'
          : '$_years ${_years == 1 ? 'year' : 'years'}',
      gateway: _status.gateway,
    );
  }

  /// Opens the checkout of [plan] and loads the saved billing details.
  Future<void> start({
    required String plan,
    required EmployerPlanStatus status,
    required EmployerPlanRules? rules,
  }) async {
    _plan = plan;
    _status = status;
    _rules = rules;
    _years = rules?.minYears ?? 1;
    _assistedJobs = rules?.assistedMin ?? 0;
    _isAssistedAdded = false;
    _errors = const {};
    _error = null;
    _loadError = null;
    _loading = true;
    notifyListeners();
    try {
      _details = await _service.fetchCheckoutUser();
    } on ApiException catch (e) {
      _loadError = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setAddress(String value) =>
      _edit(_details.copyWith(address: value), 'address');

  void setLocation(String value) =>
      _edit(_details.copyWith(location: value), 'location');

  void setZipCode(String value) =>
      _edit(_details.copyWith(zipCode: value), 'zip_code');

  void setGstExempt(String value) =>
      _edit(_details.copyWith(gstExempt: value), 'gst_exempt');

  void setGstDetails(String value) =>
      _edit(_details.copyWith(gstDetails: value), 'gst_details');

  void changeYears(int delta) {
    final rules = _rules;
    if (rules == null) return;
    _years = (_years + delta).clamp(rules.minYears, rules.maxYears);
    notifyListeners();
  }

  void setAssistedAdded({required bool isAdded}) {
    _isAssistedAdded = isAdded;
    _assistedJobs = isAdded ? 1 : 0;
    notifyListeners();
  }

  void changeAssistedJobs(int delta) {
    final rules = _rules;
    if (rules == null) return;
    _assistedJobs = (_assistedJobs + delta).clamp(
      rules.assistedMin,
      rules.assistedMax,
    );
    _isAssistedAdded = _assistedJobs > 0;
    notifyListeners();
  }

  /// Validates the form and creates the checkout session. Returns how to
  /// continue the payment, or null with [errors] or [error] set.
  Future<EmployerCheckoutHandoff?> submit({
    required String email,
    required String userRole,
  }) async {
    final isRupees = currency == EmployerCurrency.inr;
    _errors = validateEmployerPayment(
      firmName: _details.firmName,
      firstName: _details.firstName,
      lastName: _details.lastName,
      address: _details.address,
      location: _details.location,
      zipCode: _details.zipCode,
      isRupees: isRupees,
      gstExempt: _details.gstExempt,
      gstDetails: _details.gstDetails,
      isAssistedSearchAdded: _isAssistedAdded,
      assistedJobCount: _assistedJobs,
    );
    _error = null;
    if (_errors.isNotEmpty) {
      notifyListeners();
      return null;
    }
    final backendPlan = backendPlanName;
    final gateway = _status.gateway;
    _submitting = true;
    notifyListeners();
    try {
      return await _service.createCheckoutSession(
        {
          'name_of_firm': _details.firmName,
          'first_name': _details.firstName,
          'last_name': _details.lastName,
          'address': _details.address,
          'location': _details.location,
          'zip_code': _details.zipCode,
          'gst_exempt': isRupees ? _details.gstExempt.toLowerCase() : '',
          'gst_details': isRupees ? _details.gstDetails : '',
          'assisted_job_count': _assistedJobs,
          'years': _years,
          'currency': currency.key,
          'plan': backendPlan,
          'gateway': gateway,
          'email_id': email,
          'user_role': userRole,
        },
        usesRazorpayCheckout:
            gateway == _kRazorpay &&
            !backendPlan.toLowerCase().contains('basic'),
      );
    } on ApiException catch (e) {
      _error = e.message.isEmpty ? _kFallbackError : e.message;
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  void _edit(EmployerCheckoutDetails next, String errorKey) {
    _details = next;
    if (_errors.containsKey(errorKey)) {
      _errors = {..._errors}
        ..remove(errorKey)
        ..remove('gst_details');
    }
    notifyListeners();
  }
}
