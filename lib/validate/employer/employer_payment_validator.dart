import '../common/validators.dart';

bool _blank(String? value) => value == null || value.trim().isEmpty;

/// Web `employer_payment_validation`: billing details before checkout.
/// [gstExempt] is only checked for rupee payments, [assistedJobCount] only
/// when assisted search was added.
FormErrors validateEmployerPayment({
  String? firmName,
  String? firstName,
  String? lastName,
  String? address,
  String? location,
  String? zipCode,
  required bool isRupees,
  String? gstExempt,
  String? gstDetails,
  required bool isAssistedSearchAdded,
  int assistedJobCount = 0,
}) {
  final errors = <String, String>{
    if (_blank(firmName)) 'name_of_firm': 'Name of firm is required',
    if (_blank(firstName)) 'first_name': 'First name is required',
    if (_blank(lastName)) 'last_name': 'Last name is required',
    if (_blank(address)) 'address': 'Address is required',
    if (_blank(location)) 'location': 'Location is required',
    if (_blank(zipCode)) 'zip_code': 'Zip code is required',
  };
  if (isRupees) {
    if (_blank(gstExempt)) {
      errors['gst_exempt'] = 'GST exempt status is required';
    } else if (gstExempt!.toLowerCase() == 'no' && _blank(gstDetails)) {
      errors['gst_details'] = 'GST details are required';
    }
  }
  if (isAssistedSearchAdded && assistedJobCount <= 0) {
    errors['assisted_job_count'] = 'Assisted job count is required';
  }
  return errors;
}
