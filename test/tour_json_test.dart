import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/tour/tour_keys.dart';
import 'package:second_careers/json/employer/employer_tour_json.dart';
import 'package:second_careers/json/professional/tour_json.dart';

/// (title, text) of each step exactly as in the web's `json/json_data/*`
/// (`home_joy_ride_steps`, `profile_joy_ride_steps`, `pool_joy_ride_steps`),
/// in `order`.
typedef _Web = List<(String, String)>;

const _Web _professionalHome = [
  (
    'Welcome to 2nd Careers!',
    'Please take a few minutes to explore our platform',
  ),
  (
    'Manage your personal information',
    '(Keep your profile current to ensure we can match you with the best job opportunities.)',
  ),
  (
    'Continue your lifelong learning journey',
    '(Explore the Learning Page to discover resources that can enhance your skills and knowledge.)',
  ),
  (
    'Connect with other professionals',
    '(Share experiences, and seek advice by joining discussions and becoming part of our vibrant Community.)',
  ),
  (
    'Explore available job opportunities',
    '(Save or apply for jobs that interest you, and also check out our personalized jobs.)',
  ),
];
const _Web _professionalProfile = [
  (
    'Welcome to your profile section',
    'Manage your information, preferences, and showcase your skills to enhance your job search experience.',
  ),
  (
    '',
    'Upload your resume to automatically fill in your profile information, saving you time and effort.',
  ),
  (
    '',
    "Add your preferences so we can match you with jobs that align perfectly with what you're looking for!",
  ),
];
const _Web _employerHome = [
  (
    'Welcome to 2nd Careers!',
    'Manage your job postings, view applicants, and connect with experienced professionals.',
  ),
  (
    '',
    'Click here to post a new job opportunity and start discovering your ideal candidates.',
  ),
  (
    '',
    'Manage your company profile and showcase important information about your organization.',
  ),
  ('', 'View applicants for your job and review their applications.'),
  (
    '',
    'Explore professionals on the 2nd Careers platform seeking opportunities.',
  ),
];
const _Web _employerPool = [
  (
    'Welcome to the Talent Pool!',
    "Explore profiles of top talents, view their skills, experience, and education. If there is any profile that matches your requirements, please contact 2nd Careers. We will be happy to connect you. Let's get started!",
  ),
  (
    '',
    "Each profile card provides a snapshot of the candidate's key information.",
  ),
  (
    '',
    'Click here to access detailed information about the candidate, including their complete work history, skills, education, and more.',
  ),
  (
    '',
    'Search Bar Use the search bar to quickly find candidates based on specific skills, experience, education, or organization names. Start typing to see suggestions and filter results efficiently.',
  ),
];

/// Web target ids mapped to the Flutter target ids, in order.
const _professionalHomeTargets = [
  'body',
  'account_menu',
  'nav_learn',
  'community',
  'nav_jobs',
];
const _professionalProfileTargets = [
  'body',
  'profile_resume',
  'profile_preferences',
];
const _employerHomeTargets = [
  'body',
  'post_job',
  'account_menu',
  'nav_applicants',
  'nav_pool',
];
const _employerPoolTargets = [
  'body',
  'pool_card',
  'pool_invite',
  'pool_search',
];

void _expectSteps(List<TourStep> steps, _Web web, List<String> targets) {
  expect(steps.length, web.length);
  for (var i = 0; i < web.length; i++) {
    expect(steps[i].order, i + 1);
    expect(steps[i].title, web[i].$1, reason: 'title of step ${i + 1}');
    expect(steps[i].content, web[i].$2, reason: 'text of step ${i + 1}');
    expect(steps[i].target, targets[i], reason: 'target of step ${i + 1}');
    if (steps[i].target != kTourBodyTarget) {
      expect(TourKeys.byId(steps[i].target), isNotNull);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('orders steps and trims text', () {
    final json = TourJson.fromJson({
      'home': [
        {'order': 2, 'target': 'nav_jobs', 'title': ' B ', 'content': 'two'},
        {'order': 1, 'target': 'body', 'title': 'A', 'content': 'one'},
      ],
    });
    expect(json.home.map((s) => s.title), ['A', 'B']);
    expect(json.profile, isEmpty);
  });

  test('professional tours equal the web steps', () async {
    final json = await TourJson.load();
    _expectSteps(json.home, _professionalHome, _professionalHomeTargets);
    _expectSteps(
      json.profile,
      _professionalProfile,
      _professionalProfileTargets,
    );
  });

  test('employer tours equal the web steps', () async {
    final json = await EmployerTourJson.load();
    _expectSteps(json.home, _employerHome, _employerHomeTargets);
    _expectSteps(json.pool, _employerPool, _employerPoolTargets);
  });

  test('every tour target has its own key', () {
    final ids = {
      ..._professionalHomeTargets,
      ..._professionalProfileTargets,
      ..._employerHomeTargets,
      ..._employerPoolTargets,
    }..remove(kTourBodyTarget);
    final keys = ids.map(TourKeys.byId).toSet();
    expect(keys.length, ids.length);
  });
}
