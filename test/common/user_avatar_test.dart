import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/common/nav/initials_avatar.dart';
import 'package:second_careers/components/professional/home/cdn_image.dart';
import 'package:second_careers/models/common/user_summary.dart';

UserSummary _summary(String image) => UserSummary.fromJson({
      'notification_count': 0,
      'user_details': [
        {'first_name': 'Priya', 'last_name': 'Nair', 'profile_image': image},
      ],
    });

void main() {
  group('buildCdnUrl', () {
    test('joins base and path with one slash', () {
      expect(buildCdnUrl('https://cdn.test/', 'employer/logo.png'), 'https://cdn.test/employer/logo.png');
      expect(buildCdnUrl('https://cdn.test', '/employer/logo.png'), 'https://cdn.test/employer/logo.png');
    });

    test('keeps a full address and returns empty without a path or base', () {
      expect(buildCdnUrl('https://cdn.test/', 'https://other.test/a.png'), 'https://other.test/a.png');
      expect(buildCdnUrl('https://cdn.test/', ''), '');
      expect(buildCdnUrl('', 'a.png'), '');
    });
  });

  group('UserSummary.photoPath', () {
    test('is the profile_image from the user details', () {
      expect(_summary('employer/logo/acme.png').photoPath, 'employer/logo/acme.png');
    });

    test('is empty when missing or the web default picture', () {
      expect(_summary('').photoPath, '');
      expect(_summary('professional/profile-pic/default_profile_picture.png').photoPath, '');
    });
  });

  group('InitialsAvatar', () {
    testWidgets('shows initials without a photo', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: InitialsAvatar(initials: 'PN'))));
      expect(find.text('PN'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('requests the photo and falls back to initials when it fails to load', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: InitialsAvatar(initials: 'PN', imagePath: 'employer/logo/acme.png'))));
      expect(find.byType(Image), findsOneWidget);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      expect(find.text('PN'), findsOneWidget);
    });
  });
}
