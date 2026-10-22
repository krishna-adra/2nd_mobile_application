import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/common/document_kind.dart';
import 'package:second_careers/models/employer/applicant.dart';
import 'package:second_careers/models/employer/applicant_detail.dart';
import 'package:second_careers/models/employer/applicant_media.dart';

const String _cdn = 'https://cdn.example.org/';

void main() {
  test('list row reads profile_image; the default picture shows initials', () {
    final withPhoto = Applicant.fromJson({'professional_id': '1', 'profile_image': 'professional/profile-pic/a.png'});
    final byDefault = Applicant.fromJson({'professional_id': '2', 'profile_image': 'professional/profile-pic/default_profile_picture.png'});
    expect(withPhoto.profileImage, 'professional/profile-pic/a.png');
    expect(byDefault.profileImage, isEmpty);
    expect(Applicant.fromJson({'professional_id': '3'}).profileImage, isEmpty);
    expect(withPhoto.copyWith(notes: 'x').profileImage, withPhoto.profileImage);
  });

  test('photo and document URLs join the CDN base like the web', () {
    expect(applicantDocumentUrl('professional/resume/cv.pdf', base: _cdn), '${_cdn}professional/resume/cv.pdf');
    expect(applicantDocumentUrl('professional/resume/cv.pdf', base: 'https://cdn.example.org'), '${_cdn}professional/resume/cv.pdf');
    expect(applicantDocumentUrl('', base: _cdn), isNull);
  });

  test('detail keeps full document paths and drops folder-only values', () {
    final detail = ApplicantDetail.fromJson({
      'professional_id': '1',
      'profile_image': 'professional/profile-pic/p.png',
      'resume_name': 'professional/resume/cv.pdf',
      'cover_letter_name': 'professional/cover-letter/',
    });
    expect(detail.profileImage, 'professional/profile-pic/p.png');
    expect(detail.resumePath, 'professional/resume/cv.pdf');
    expect(detail.resumeName, 'cv.pdf');
    expect(detail.coverLetterPath, isEmpty);
    expect(detail.coverLetterName, isEmpty);
    expect(detail.copyWith(notes: 'n').resumePath, detail.resumePath);
  });

  test('document kind comes from the extension', () {
    expect(DocumentKind.of('${_cdn}a/b.PDF?x=1'), DocumentKind.pdf);
    expect(DocumentKind.of('${_cdn}a/photo.jpeg'), DocumentKind.image);
    expect(DocumentKind.of('${_cdn}a/letter.docx'), DocumentKind.other);
    expect(DocumentKind.of('${_cdn}a/noext'), DocumentKind.other);
  });
}
