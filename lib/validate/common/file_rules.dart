/// Accepted types and sizes for uploads, with the web app's messages
/// (`components/file_dropzone`, `handle_upload_profile_pic`,
/// `handle_update_user_resume` and the career story file input).
const int kBytesPerMegabyte = 1024 * 1024;
const int kDocumentMaxMegabytes = 5;

class FileRule {
  const FileRule({
    required this.extensions,
    required this.invalidTypeMessage,
    this.maxBytes,
    this.prefixNameInMessages = false,
  });

  /// Lower-case extensions without the dot.
  final List<String> extensions;
  final String invalidTypeMessage;
  final int? maxBytes;

  /// The web dropzone writes "name: invalid file type" and "name exceeds the size limit".
  final bool prefixNameInMessages;
}

abstract final class FileRules {
  /// Profile resume: PDF only (web `handle_update_user_resume`).
  static const profileResume = FileRule(
    extensions: ['pdf'],
    invalidTypeMessage: 'Only pdf format is supported.',
  );

  /// Signup step 3 resume: PDF only (web career story file input).
  static const signupResume = FileRule(
    extensions: ['pdf'],
    invalidTypeMessage: 'Please upload PDF files only.',
  );

  /// Job apply resume and cover letter: PDF, 5MB (web dropzone options).
  static const applyDocument = FileRule(
    extensions: ['pdf'],
    invalidTypeMessage: 'invalid file type',
    maxBytes: kDocumentMaxMegabytes * kBytesPerMegabyte,
    prefixNameInMessages: true,
  );

  /// Profile intro video: MP4 only (web `VideoUploadCard`, `accept="video/mp4"`).
  static const profileVideo = FileRule(
    extensions: ['mp4'],
    invalidTypeMessage: 'Only mp4 video format is supported.',
  );

  /// Profile photo (web `profile_image_support_format`).
  static const profileImage = FileRule(
    extensions: ['png', 'jpg', 'jpeg', 'heic'],
    invalidTypeMessage: 'Only png, jpg, jpeg, heic formats are supported.',
  );
}

/// The lower-case extension of [name], or an empty string when it has none.
String fileExtension(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

/// Error message for a file that breaks [rule], or null when it is fine.
String? validatePickedFile({
  required String name,
  required int size,
  required FileRule rule,
}) {
  if (!rule.extensions.contains(fileExtension(name))) {
    return rule.prefixNameInMessages
        ? '$name: ${rule.invalidTypeMessage}'
        : rule.invalidTypeMessage;
  }
  final limit = rule.maxBytes;
  if (limit != null && size > limit) return '$name exceeds the size limit';
  return null;
}
