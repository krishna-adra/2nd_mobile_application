import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/employer_org_profile.dart';
import 'package:second_careers/models/employer/team_access.dart';

HiringMember _member(String role, {String email = 'someone@northwind.example'}) => HiringMember(
      userId: '1',
      firstName: 'A',
      lastName: 'B',
      designation: '',
      countryCode: '91',
      phoneNumber: '98450 11204',
      email: email,
      roleName: role,
      managedPosts: 0,
    );

void main() {
  const owner = TeamViewer(userRole: 'employer', email: 'owner@northwind.example', pricingCategory: 'Premium');
  const admin = TeamViewer(userRole: 'employer_sub_admin', email: 'admin@northwind.example', pricingCategory: 'Premium');
  const recruiter = TeamViewer(userRole: 'recruiter', email: 'rec@northwind.example', pricingCategory: 'Premium');

  group('edit and delete rules (web EmployerDetailsCard)', () {
    test('the owner edits everyone and deletes admins and recruiters', () {
      expect(owner.canEdit(_member(kOwnerRole)), isTrue);
      expect(owner.canDelete(_member(kOwnerRole)), isFalse);
      expect(owner.canDelete(_member(kAdminRole)), isTrue);
      expect(owner.canDelete(_member(kRecruiterRole)), isTrue);
    });

    test('an admin edits self and recruiters, deletes recruiters', () {
      expect(admin.canEdit(_member(kOwnerRole)), isFalse);
      expect(admin.canEdit(_member(kAdminRole)), isFalse);
      expect(admin.canEdit(_member(kAdminRole, email: 'ADMIN@northwind.example')), isTrue);
      expect(admin.canEdit(_member(kRecruiterRole)), isTrue);
      expect(admin.canDelete(_member(kRecruiterRole)), isTrue);
      expect(admin.canDelete(_member(kAdminRole)), isFalse);
    });

    test('a recruiter edits only themselves and deletes nobody', () {
      expect(recruiter.canEdit(_member(kRecruiterRole)), isFalse);
      expect(recruiter.canEdit(_member(kRecruiterRole, email: 'rec@northwind.example')), isTrue);
      expect(recruiter.canDelete(_member(kRecruiterRole)), isFalse);
    });
  });

  group('plan user limits', () {
    test('Basic holds one user, Premium two, Platinum five', () {
      expect(const TeamViewer(userRole: 'employer', email: '', pricingCategory: 'Basic').userLimit, 1);
      expect(owner.userLimit, 2);
      expect(const TeamViewer(userRole: 'employer', email: '', pricingCategory: 'Platinum').userLimit, 5);
      expect(const TeamViewer(userRole: 'employer', email: '', pricingCategory: 'trialing').userLimit, isNull);
    });

    test('adding is off at the limit and for recruiters', () {
      expect(owner.canAddUsers(1), isTrue);
      expect(owner.canAddUsers(2), isFalse);
      expect(owner.isPlanFull(2), isTrue);
      expect(recruiter.canAddUsers(0), isFalse);
      expect(recruiter.isPlanFull(0), isFalse);
    });
  });

  group('HiringMember and EmployerOrgProfile', () {
    test('reads the dashboard json', () {
      final profile = EmployerOrgProfile.fromJson({
        'company_name': 'Northwind Labs',
        'profile_image': 'employer/logo/default_profile_picture.png',
        'pricing_category': 'Basic',
        'city': 'Pune',
        'country': 'India',
        'hiring_team': [
          {'user_id': 5, 'first_name': 'Priya', 'last_name': 'Nair', 'country_code': '+91', 'phone_number': '98450 11204', 'role_name': 'OWNER', 'assigned_jobs_count': 2},
        ],
      });
      expect(profile.initials, 'NL');
      expect(profile.hasLogo, isFalse);
      expect(profile.location, 'Pune, India');
      expect(profile.planLabel, 'Express');
      final owner = profile.team.single;
      expect(owner.isOwner, isTrue);
      expect(owner.accessLabel, 'Owner access');
      expect(owner.phoneLabel, '+91 98450 11204');
      expect(owner.managedPosts, 2);
    });
  });
}
