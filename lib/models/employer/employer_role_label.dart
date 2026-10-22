/// How the account menu names an employer user's role: the backend's
/// `user_role` `employer` is the owner, `employer_sub_admin` an admin.
String employerRoleLabel(String userRole) => switch (userRole) {
  'employer' => 'Owner',
  'employer_sub_admin' => 'Admin',
  'recruiter' => 'Recruiter',
  _ => '',
};

/// The plan as shown to the user: the web sells "Basic" as "Express".
String employerPlanLabel(String pricingCategory) {
  if (pricingCategory.isEmpty) return '';
  return '${pricingCategory == 'Basic' ? 'Express' : pricingCategory} plan';
}
