import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/profile/resume_card.dart';
import 'package:second_careers/models/professional/profile_data.dart';

void main() {
  ProfileData parse(Map<String, dynamic> json) => ProfileData.fromJson(json);

  test('parse error shows only when a resume is uploaded', () {
    expect(
      shouldShowResumeParseError(
        parse({
          'resume_name': 'cv.pdf',
          'resume_parse_error': 'Could not read',
        }),
      ),
      isTrue,
    );
    expect(
      shouldShowResumeParseError(
        parse({'resume_parse_error': 'Could not read'}),
      ),
      isFalse,
    );
    expect(
      shouldShowResumeParseError(parse({'resume_name': 'cv.pdf'})),
      isFalse,
    );
  });
}
