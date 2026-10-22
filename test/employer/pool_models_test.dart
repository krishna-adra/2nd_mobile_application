import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/pool_filters.dart';
import 'package:second_careers/models/employer/pool_invite_job.dart';
import 'package:second_careers/models/employer/pool_page.dart';
import 'package:second_careers/models/employer/pool_professional.dart';

void main() {
  group('PoolFilters', () {
    const filters = PoolFilters(
      country: 'India',
      cities: ['Pune, India', 'Mumbai, India'],
      genders: ['Female'],
      industries: ['Finance'],
      experience: ['25 Yrs +'],
    );

    test('counts the groups that have a value', () {
      expect(filters.activeCount, 5);
      expect(const PoolFilters().isEmpty, isTrue);
    });

    test('builds the search body the web sends', () {
      final body = filters.toRequest(searchText: 'CHRO', page: 2);
      expect(body['search_text'], 'CHRO');
      expect(body['page_number'], 2);
      expect(body['flag'], '');
      expect(body['pagination_flag'], '');
      expect(body['location'], ['Pune&&&&&India', 'Mumbai&&&&&India']);
      expect(body['country'], ['India']);
      expect(body['gender'], ['Female']);
      expect(body['industry_sector'], ['Finance']);
      expect(body['experience'], ['25 Yrs +']);
      expect(body['sector'], isEmpty);
      expect(body['functional_specification'], isEmpty);
    });

    test('sends the first-page flags only when asked', () {
      final body = filters.toRequest(searchText: '', page: 1, firstPageFlags: true);
      expect(body['flag'], 'filter_in_search');
      expect(body['pagination_flag'], 'first_page');
    });

    test('the All country is sent as Others', () {
      expect(const PoolFilters(country: 'All').toRequest(searchText: '', page: 1)['country'], ['Others']);
    });

    test('removes one chip', () {
      expect(filters.without('Pune, India').cities, ['Mumbai, India']);
      expect(filters.without('India').country, '');
      expect(filters.without('Finance').industries, isEmpty);
      expect(filters.chipLabels, ['India', 'Pune, India', 'Mumbai, India', 'Female', 'Finance', '25 Yrs +']);
    });
  });

  group('PoolProfessional', () {
    final professional = PoolProfessional.fromJson({
      'professional_id': '2C-PR-104518',
      'about': ' About text ',
      'location_preference': 'Hybrid',
      'willing_to_relocate': 'Yes',
      'yrs_of_experience': 22,
      'ranking_score': 0.874,
      'experience': [
        {'job_title': 'Chief Human Resources Officer', 'company_name': 'Lumen Payments Pvt. Ltd.', 'start_date': '2016-04', 'end_date': 'Present'},
      ],
      'skills': [
        {'skill_name': 'Fintech', 'skill_level': 'Expert'},
      ],
    });

    test('reads the summary fields', () {
      expect(professional.numericId, '104518');
      expect(professional.headline, 'Chief Human Resources Officer');
      expect(professional.company, 'Lumen Payments Pvt. Ltd.');
      expect(professional.about, 'About text');
      expect(professional.experienceLabel, '22 years experience');
      expect(professional.relocateLabel, 'Willing to relocate');
      expect(professional.rankingLabel, '87%');
      expect(professional.skills.single.name, 'Fintech');
    });

    test('falls back when there is no experience', () {
      const bare = PoolProfessional(professionalId: '2C-PR-1', yearsOfExperience: 1, willingToRelocate: 'No');
      expect(bare.headline, 'Professional');
      expect(bare.experienceLabel, '1 year experience');
      expect(bare.relocateLabel, 'Not relocating');
      expect(bare.rankingLabel, isEmpty);
    });

    test('merge keeps the summary and adds the full sections', () {
      final detail = PoolProfessional.fromJson({
        'about': 'Longer about',
        'education': [
          {'degree_level': 'MBA', 'institute_name': 'Institute', 'start_date': '2002', 'end_date': '2004'},
        ],
        'languages': [
          {'language_known': 'English', 'language_level': 'Fluent'},
        ],
        'preferences': 'Open to advisory roles',
      });
      final merged = professional.merge(detail);
      expect(merged.professionalId, '2C-PR-104518');
      expect(merged.location, isEmpty);
      expect(merged.about, 'Longer about');
      expect(merged.experience, hasLength(1));
      expect(merged.education.single.degreeLevel, 'MBA');
      expect(merged.languages.single.name, 'English');
      expect(merged.preferences, 'Open to advisory roles');
    });
  });

  test('PoolPage reads the list and counts pages', () {
    final page = PoolPage.fromJson({
      'total_professionals': 195,
      'final_result': [
        {'professional_id': 'a'},
        {'professional_id': 'b'},
      ],
    });
    expect(page.professionals, hasLength(2));
    expect(page.pageCount, 20);
    expect(PoolPage.fromJson(const {}).pageCount, 0);
  });

  test('PoolInviteJob marks applied jobs', () {
    final open = PoolInviteJob.fromJson({'id': 1, 'job_title': 'CFO', 'job_status': 'Open'});
    final applied = PoolInviteJob.fromJson({'id': 2, 'job_title': 'VP', 'job_status': 'Applied'});
    expect(open.isApplied, isFalse);
    expect(open.label, 'CFO');
    expect(applied.isApplied, isTrue);
    expect(applied.label, 'VP (Applied)');
  });
}
