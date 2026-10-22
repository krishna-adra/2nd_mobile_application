import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/services/auth/auth_service.dart';
import 'package:second_careers/services/professional/profile_service.dart';
import 'package:second_careers/utils/hash.dart';

import '../support/memory_token_storage.dart';
import '../support/recording_client.dart';

void main() {
  group('profile requests match the web', () {
    late RecordingBackend backend;
    late ProfileService service;

    setUp(() {
      backend = RecordingBackend();
      service = ProfileService(backend.api);
    });

    test('every section posts to its web endpoint with the web body', () async {
      await service.updatePersonalDetails({'city': 'Pune'});
      await service.updateAbout('hi');
      await service.updatePreferences('pref');
      await service.saveExperience({'job_title': 'CEO'});
      await service.deleteExperience(1);
      await service.saveEducation({'degree_level': 'MBA'});
      await service.deleteEducation(2);
      await service.saveSkill({'skill_name': 'Go', 'skill_level': 'Expert', 'is_edit': false});
      await service.deleteSkill(3);
      await service.saveLanguage({'language_known': 'Tamil', 'language_level': 'Native', 'is_edit': false});
      await service.deleteLanguage(4);
      await service.saveAdditionalInfo({'title': 'T', 'description': 'D'});
      await service.deleteAdditionalInfo(5);
      await service.saveSocialLink({'title': 'In', 'url': 'https://x.test'});
      await service.deleteSocialLink(6);
      await service.deletePhoto();
      final sent = {for (final r in backend.requests) r.path: r.json};
      expect(sent['/professional_profile_update'], {'city': 'Pune'});
      expect(sent['/professional_about_update'], {'about': 'hi'});
      expect(sent['/professional_preferences_update'], {'preferences': 'pref'});
      expect(sent['/professional_experience_update'], {'job_title': 'CEO'});
      expect(sent['/professional_experience_delete'], {'experience_id': 1});
      expect(sent['/professional_education_update'], {'degree_level': 'MBA'});
      expect(sent['/professional_education_delete'], {'education_id': 2});
      expect(sent['/professional_skills_update'], {'skill_name': 'Go', 'skill_level': 'Expert', 'is_edit': false});
      expect(sent['/professional_skill_delete'], {'skill_id': 3});
      expect(sent['/professional_language_update']!['language_known'], 'Tamil');
      expect(sent['/professional_language_delete'], {'language_id': 4});
      expect(sent['/update_professional_additional_info'], {'title': 'T', 'description': 'D'});
      expect(sent['/delete_professional_additional_info'], {'info_id': 5});
      expect(sent['/professional_socail_link_update'], {'title': 'In', 'url': 'https://x.test'});
      expect(sent['/professional_social_link_delete'], {'link_id': 6});
      expect(sent['/delete_user_profile_pic'], <String, dynamic>{});
      expect(backend.requests.every((r) => r.method == 'POST'), isTrue);
    });

    test('resume delete is a GET; the dashboard is a multipart POST', () async {
      backend.replies['/professional_profile_dashboard'] = (_) => {'error_code': 0, 'data': <String, dynamic>{}};
      await service.deleteResume();
      await service.fetchProfile();
      expect(backend.requests[0].method, 'GET');
      expect(backend.requests[0].path, '/delete_user_resume');
      expect(backend.requests[1].method, 'POST');
      expect(backend.requests[1].path, '/professional_profile_dashboard');
    });
  });

  group('signup requests match the web', () {
    late RecordingBackend backend;
    late AuthService auth;

    setUp(() {
      backend = RecordingBackend();
      auth = AuthService(backend.api, MemoryTokenStorage());
    });

    test('step 1 posts flag, hashed password and Y/N flags to /professional_register', () async {
      await auth.registerAccount(email: 'a@b.co', password: 'Pass@123', searchAuthorization: false);
      final r = backend.requests.single;
      expect(r.path, '/professional_register');
      expect(r.json, {
        'flag': 'new_user_signup',
        'email_id': 'a@b.co',
        'login_mode': 'Manual',
        'user_pwd': sha256Hex('Pass@123'),
        'is_age_verified': 'Y',
        'search_authorization': 'N',
      });
    });

    test('step 2 adds the about_you flag', () async {
      await auth.saveAboutYou({'first_name': 'A', 'location': 'Pune, India', 'city': 'Pune'});
      expect(backend.requests.single.json['flag'], 'about_you');
      expect(backend.requests.single.json['location'], 'Pune, India');
    });

    test('step 3 is always multipart; with no resume file is the text []', () async {
      await auth.saveCareerStory({'years_of_experience': '12', 'industry_sector': 'A,B', 'sector': 'S', 'functional_specification': 'F', 'email_id': 'a@b.co'});
      final r = backend.requests.single;
      expect(r.path, '/professional_register');
      expect(r.body, isNull);
      expect(r.fields['flag'], 'your_career_story');
      expect(r.fields['years_of_experience'], '12');
      expect(r.fields['industry_sector'], 'A,B');
      expect(r.fields['file'], '[]');
    });
  });
}
