import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/validate/common/file_rules.dart';

void main() {
  group('fileExtension', () {
    test('lower-cases the last extension', () => expect(fileExtension('My.Resume.PDF'), 'pdf'));
    test('is empty without a dot', () => expect(fileExtension('resume'), ''));
  });

  group('profile resume', () {
    String? check(String name, [int size = 1]) => validatePickedFile(name: name, size: size, rule: FileRules.profileResume);

    test('accepts a pdf of any size', () => expect(check('cv.pdf', 50 * kBytesPerMegabyte), isNull));
    test('rejects other types with the web message', () => expect(check('cv.docx'), 'Only pdf format is supported.'));
    test('rejects a name with no extension', () => expect(check('cv'), 'Only pdf format is supported.'));
  });

  group('signup resume', () {
    test('uses the career story message', () {
      expect(validatePickedFile(name: 'a.png', size: 1, rule: FileRules.signupResume), 'Please upload PDF files only.');
    });
  });

  group('job apply documents', () {
    String? check(String name, int size) => validatePickedFile(name: name, size: size, rule: FileRules.applyDocument);

    test('accepts exactly 5MB', () => expect(check('cv.pdf', 5 * kBytesPerMegabyte), isNull));
    test('rejects one byte over 5MB', () => expect(check('cv.pdf', 5 * kBytesPerMegabyte + 1), 'cv.pdf exceeds the size limit'));
    test('names the file in the type message', () => expect(check('cv.txt', 10), 'cv.txt: invalid file type'));
  });

  group('profile image', () {
    String? check(String name) => validatePickedFile(name: name, size: 1, rule: FileRules.profileImage);

    test('accepts png, jpg, jpeg and heic in any case', () {
      for (final name in ['a.png', 'a.JPG', 'a.jpeg', 'a.HEIC']) {
        expect(check(name), isNull, reason: name);
      }
    });
    test('rejects gif with the web message', () => expect(check('a.gif'), 'Only png, jpg, jpeg, heic formats are supported.'));
  });
}
