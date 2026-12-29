import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/tailor_models.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'diff_text.dart';
import 'profile_section_view.dart';
import 'resume_button.dart';
import 'resume_page_images.dart';

/// The customised resume as it stands, section by section; a section Navi
/// customised carries a "Customised for this job" tag, the one being worked on
/// "Updating now". When every step is done the real pages are shown (web
/// `TailoredPanel`). With [before] the changed words are highlighted
/// (Compare "After"); [show] lists the sections to render (all when null).
class TailoredPanel extends StatelessWidget {
  const TailoredPanel({
    super.key,
    required this.view,
    required this.data,
    this.before,
    this.show,
    this.profile,
    this.profileBefore,
    this.profileKeys = const [],
    this.onDownload,
    this.onEdit,
  });

  final TailorView view;
  final ResumeBuilderJson data;
  final TailorView? before;
  final List<String>? show;
  final Map<String, dynamic>? profile;
  final Map<String, dynamic>? profileBefore;
  final List<String> profileKeys;

  /// "Choose Resume Template".
  final VoidCallback? onDownload;
  final ProfileEditCallback? onEdit;

  bool _shown(String key) => show == null || show!.contains(key);

  bool get _canEdit => profile != null && onEdit != null;

  @override
  Widget build(BuildContext context) {
    if (view.isPages) return _pages();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_shown('head')) _head(),
        if (_shown('about') && view.summary.isNotEmpty)
          _Section(
            title: 'About',
            done: view.isTailored('about'),
            current: view.current == 'about',
            children: [
              DiffText(text: view.summary, original: before?.summary),
              if (_canEdit) _edit('About', () => onEdit!('about', null)),
            ],
          ),
        if (_shown('relevant') && view.highlights.isNotEmpty)
          _Section(
            title: 'Relevant Experience',
            done: view.isTailored('relevant'),
            current: view.current == 'relevant',
            children: [_lines(view.highlights, before?.highlights)],
          ),
        if (_shown('skills') && view.skills.isNotEmpty)
          _Section(
            title: 'Skills',
            done: view.isTailored('skills'),
            current: view.current == 'skills',
            children: [
              const Text(
                'Skills Your Resume Will Highlight',
                style: AppText.bodySmall,
              ),
              _chips(view.skills, before?.skills),
              if (view.otherSkills.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Additional Skills Your Profile Will Showcase',
                  style: AppText.bodySmall,
                ),
                _chips(view.otherSkills, before?.otherSkills),
              ],
              if (_canEdit) _edit('Skills', () => onEdit!('skill', null)),
            ],
          ),
        if (_shown('experience') && view.experience.isNotEmpty) _experience(),
        if (_shown('education')) _education(),
        if (_shown('certifications') && view.certifications.isNotEmpty)
          _Section(
            title: 'Certifications & Training',
            children: [_lines(view.certifications, before?.certifications)],
          ),
        if (_shown('volunteering') &&
            (view.volunteering.isNotEmpty || view.volunteeringLines.isNotEmpty))
          _Section(
            title: 'Volunteer Work',
            children: [
              for (final job in view.volunteering) _job(job, null),
              if (view.volunteeringLines.isNotEmpty)
                _lines(view.volunteeringLines, null),
            ],
          ),
        if (_shown('languages') && view.languages.isNotEmpty)
          _Section(
            title: 'Languages',
            children: [
              _chips(view.languages, before?.languages),
              if (_canEdit)
                _edit('Languages', () => onEdit!('languages', null)),
            ],
          ),
      ],
    );
  }

  Widget _pages() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Resume customised for ${view.targetTitle}',
        style: AppText.titleSmall,
      ),
      Text(
        '${view.images.length} page${view.images.length > 1 ? 's' : ''} · your profile is unchanged',
        style: AppText.bodySmall,
      ),
      if (onDownload != null && _shown('head')) ...[
        const SizedBox(height: 8),
        ResumeButton(
          label: 'Choose Resume Template',
          isPrimary: true,
          onPressed: onDownload,
        ),
      ],
      const SizedBox(height: 8),
      ResumePageImages(images: view.images, label: 'Customised resume'),
    ],
  );

  Widget _head() => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          view.isDone
              ? 'Your resume for ${view.targetTitle} is ready'
              : 'Customising your resume for ${view.targetTitle}',
          style: AppText.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          view.isDone
              ? 'Choose a template to see it laid out as a resume and download it. Your profile is unchanged.'
              : "Your original profile will remain unchanged. I'll create a separate customised resume for this role.",
          style: AppText.bodySmall,
        ),
        if (view.isDone && onDownload != null) ...[
          const SizedBox(height: 8),
          ResumeButton(
            label: 'Choose Resume Template',
            isPrimary: true,
            onPressed: onDownload,
          ),
        ],
        if (view.name.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(view.name, style: AppText.titleMedium),
        ],
        if (view.headline.isNotEmpty)
          Text(view.headline, style: AppText.bodyMedium),
        if (view.contact.isNotEmpty)
          Text(view.contact, style: AppText.bodySmall),
      ],
    ),
  );

  Widget _experience() {
    final jobs = view.experience;
    final oldJobs = before?.experience;
    return _Section(
      title: 'Experience',
      children: [
        for (var i = 0; i < jobs.length; i++)
          _job(
            jobs[i],
            oldJobs == null
                ? null
                : oldJobs.where((o) => o.title == jobs[i].title).firstOrNull ??
                      (oldJobs.length == jobs.length ? oldJobs[i] : null),
            isCompare: before != null,
            source: _sourceEntry(jobs[i], i, jobs.length),
          ),
      ],
    );
  }

  /// The profile entry a customised job comes from: by title and company, or
  /// by position when the customised resume has as many entries.
  Map<String, dynamic>? _sourceEntry(TailorJob job, int index, int count) {
    final entries =
        (profile?['experience'] as List?)?.cast<Map<String, dynamic>>() ??
        const [];
    final text = '${job.title} ${job.subline}'.toLowerCase();
    bool has(Object? part) =>
        part != null &&
        part.toString().isNotEmpty &&
        text.contains(part.toString().toLowerCase());
    final found = entries
        .where(
          (e) =>
              has(e['job_title']) &&
              (e['company_name'] == null || has(e['company_name'])),
        )
        .firstOrNull;
    return found ?? (count == entries.length ? entries[index] : null);
  }

  Widget _job(
    TailorJob job,
    TailorJob? old, {
    bool isCompare = false,
    Map<String, dynamic>? source,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DiffText(
              text: job.title,
              original: isCompare ? (old?.title ?? '') : null,
              style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
            ),
            _Tag(done: job.isTailored, current: job.isCurrent),
          ],
        ),
        if (job.subline.isNotEmpty)
          DiffText(
            text: job.subline,
            original: isCompare ? (old?.subline ?? '') : null,
            style: AppText.bodySmall,
          ),
        if (job.bullets.isNotEmpty)
          _lines(job.bullets, isCompare ? (old?.bullets ?? const []) : null),
        if (source != null && _canEdit)
          _edit(job.title, () => onEdit!('experience', source)),
      ],
    ),
  );

  Widget _education() {
    final educationProfile = profile?['education'];
    if (educationProfile is List && educationProfile.isNotEmpty) {
      // Education is not customised: the profile's own section.
      return ProfileSectionView(
        section: 'education',
        name: data.sectionNames['education']!,
        profile: profile!,
        onEdit: onEdit,
        changedKeys: profileKeys,
        before: profileBefore,
      );
    }
    if (view.education.isEmpty) return const SizedBox.shrink();
    return _Section(
      title: 'Education',
      children: [_lines(view.education, before?.education)],
    );
  }

  Widget _edit(String label, VoidCallback onTap) => Align(
    alignment: Alignment.centerRight,
    child: Semantics(
      button: true,
      label: 'Edit $label',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            'Edit',
            style: AppText.bodyMedium.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _lines(List<String> items, List<String>? original) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• '),
              Expanded(
                child: DiffText(
                  text: items[i],
                  original: original == null
                      ? null
                      : (i < original.length ? original[i] : ''),
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _chips(List<String> items, List<String>? original) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final s in items)
        _Pill(text: s, highlighted: original != null && !original.contains(s)),
      if (original != null)
        for (final s in original.where((o) => !items.contains(o)))
          _Pill(text: s, removed: true),
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    this.highlighted = false,
    this.removed = false,
  });

  final String text;
  final bool highlighted;
  final bool removed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: highlighted ? AppColors.successTint : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      text,
      style: AppText.bodyMedium.copyWith(
        decoration: removed ? TextDecoration.lineThrough : null,
        color: removed ? AppColors.error : null,
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.done, required this.current});

  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    if (!done && !current) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: current ? AppColors.successTint : AppColors.primaryTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        current ? 'Updating now' : 'Customised for this job',
        style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
    this.done = false,
    this.current = false,
  });

  final String title;
  final bool done;
  final bool current;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.field),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: AppText.titleSmall),
            _Tag(done: done, current: current),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ...children,
      ],
    ),
  );
}
