import '../common/json_read.dart';

const String _kYes = 'Yes';
const String _kNo = 'No';

/// Billing details of the checkout form (web: `checkout_params`). The firm and
/// contact names come from the account and cannot be edited; the rest is
/// filled in before paying.
class EmployerCheckoutDetails {
  const EmployerCheckoutDetails({
    this.firmName = '',
    this.firstName = '',
    this.lastName = '',
    this.address = '',
    this.location = '',
    this.zipCode = '',
    this.gstExempt = '',
    this.gstDetails = '',
  });

  factory EmployerCheckoutDetails.fromJson(Map<String, dynamic> json) =>
      EmployerCheckoutDetails(
        firmName: readString(json, 'name_of_firm'),
        firstName: readString(json, 'first_name'),
        lastName: readString(json, 'last_name'),
        address: readString(json, 'address'),
        location: readString(json, 'location'),
        zipCode: readString(json, 'zip_code'),
        gstExempt: _normaliseChoice(readString(json, 'gst_exempt')),
        gstDetails: readString(json, 'gst_details'),
      );

  final String firmName;
  final String firstName;
  final String lastName;
  final String address;

  /// "City, Country", as the web keeps it.
  final String location;
  final String zipCode;

  /// `Yes`, `No` or empty while unanswered.
  final String gstExempt;
  final String gstDetails;

  /// GST details are asked only from employers that are not exempt.
  bool get needsGstDetails => gstExempt == _kNo;

  EmployerCheckoutDetails copyWith({
    String? address,
    String? location,
    String? zipCode,
    String? gstExempt,
    String? gstDetails,
  }) => EmployerCheckoutDetails(
    firmName: firmName,
    firstName: firstName,
    lastName: lastName,
    address: address ?? this.address,
    location: location ?? this.location,
    zipCode: zipCode ?? this.zipCode,
    gstExempt: gstExempt ?? this.gstExempt,
    gstDetails: gstDetails ?? this.gstDetails,
  );
}

String _normaliseChoice(String raw) => switch (raw.toLowerCase()) {
  'yes' => _kYes,
  'no' => _kNo,
  _ => '',
};
