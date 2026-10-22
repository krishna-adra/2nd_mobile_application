/// Whether a form field must be filled in, may be left empty, or carries no
/// marker at all (search boxes, read-only values). Mirrors the web, where a
/// mandatory field shows a red `*` after its label.
enum FieldRequirement {
  /// Label followed by a red asterisk.
  required,

  /// Label followed by a muted "(optional)".
  optional,

  /// Plain label.
  none;

  /// Maps the common `isRequired` flag of validators: true is [required],
  /// false is [optional].
  static FieldRequirement of({required bool isRequired}) =>
      isRequired ? FieldRequirement.required : FieldRequirement.optional;
}
