import '../../public/app_images.dart';

/// One onboarding page: hero photo, headline and supporting line.
typedef OnboardingSlide = ({
  String image,
  String imageLabel,
  String title,
  String body,
  String? badge,
});

const List<OnboardingSlide> kOnboardingSlides = [
  (
    image: AppImages.onboardingMeeting,
    imageLabel: 'Professionals in a working session',
    title: 'Your experience\nopens new doors.',
    body: 'Meet founders looking for CXOs, advisors, consultants and board members.',
    badge: '12k+ professionals',
  ),
  (
    image: AppImages.onboardingPath,
    imageLabel: 'A professional walking down a lit corridor',
    title: 'Roles that value\nyour journey.',
    body: 'Discover curated full-time, advisory, consulting and board opportunities.',
    badge: null,
  ),
  (
    image: AppImages.onboardingSkyline,
    imageLabel: 'City towers seen from below',
    title: 'Keep growing,\nyour way.',
    body: 'Join live sessions, on-demand programmes and expert-led resources.',
    badge: null,
  ),
];
