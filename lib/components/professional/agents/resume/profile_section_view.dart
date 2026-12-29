import 'package:flutter/material.dart';

import '../../../../models/common/json_read.dart';
import '../../../../models/professional/resume_builder/resume_compare.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'diff_text.dart';

/// Called to edit a whole section, or one [entry] of Experience / Education.
typedef ProfileEditCallback = void Function(
  String section,
  Map<String, dynamic>? entry,
);

/// One section of the profile panel. Without [onEdit] it is read-only;
/// [changedKeys] and [before] (the Compare "After" side) highlight the words
/// that changed (web `ProfileSection`).
class ProfileSectionView extends StatelessWidget {
  const ProfileSectionView({
    super.key,
    required this.section,
    required this.name,
    required this.profile,
    this.onEdit,
    this.changedKeys = const [],
    this.before,
  });

  final String section;
  final String name;
  final Map<String, dynamic> profile;
  final ProfileEditCallback? onEdit;
  final List<String> changedKeys;
  final Map<String, dynamic>? before;

  List<Map<String, dynamic>> _items(Map<String, dynamic>? p) =>
      readList(p?[kProfileListFields[section] ?? section]);

  /// The original text of what is shown, so the changed words highlight (null
  /// when nothing changed there).
  String? _orig(String key, String? old) =>
      changedKeys.contains(key) ? (old ?? '') : null;

  String get _about {
    final about = profile['about'];
    return about is Map ? (about['text'] ?? '').toString() : '';
  }

  @override
  Widget build(BuildContext context) {
    final items = _items(profile);
    final text = switch (section) {
      'about' => _about,
      'preferences' => (profile['preferences'] ?? '').toString(),
      _ => '',
    };
    final isEmpty = switch (section) {
      'about' || 'preferences' => text.isEmpty,
      _ => items.isEmpty,
    };
    return Container(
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
          Row(
            children: [
              Expanded(child: Text(name, style: AppText.titleSmall)),
              if (onEdit != null &&
                  !const ['experience', 'education'].contains(section) &&
                  section != 'volunteering')
                _EditLink(
                  label: 'Edit $name',
                  onTap: () => onEdit!(section, null),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (isEmpty)
            Text(
              'Not yet added',
              style: AppText.bodyMedium.copyWith(color: AppColors.muted),
            )
          else
            ..._body(items, text),
        ],
      ),
    );
  }

  List<Widget> _body(List<Map<String, dynamic>> items, String text) {
    switch (section) {
      case 'about':
        return [DiffText(text: text, original: _orig('about', _beforeAbout))];
      case 'preferences':
        return [
          DiffText(
            text: text,
            original: _orig(
              'preferences',
              (before?['preferences'] ?? '').toString(),
            ),
          ),
        ];
      case 'experience':
      case 'education':
        return [for (final entry in items) _entry(entry)];
      case 'skill':
        return [_skills(items)];
      case 'languages':
        return [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final l in items)
                _Chip(
                  child: DiffText(
                    text: _languageText(l),
                    original: _orig(
                      'languages:${l['id']}',
                      _languageText(
                        _items(before).firstWhere(
                          (o) => o['id'] == l['id'],
                          orElse: () => const {},
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ];
      case 'social_links':
        return [
          for (final l in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: DiffText(
                text: '${l['title']}: ${l['url']}',
                original: _orig('social_links:${l['id']}', () {
                  final old = _items(before).firstWhere(
                    (o) => o['id'] == l['id'],
                    orElse: () => const {},
                  );
                  return '${old['title'] ?? ''}: ${old['url'] ?? ''}';
                }()),
              ),
            ),
        ];
      case 'volunteering':
        return [
          for (final v in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [v['title'], v['organisation']]
                        .where((e) => e != null && e.toString().isNotEmpty)
                        .join(' | '),
                    style: AppText.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final b
                      in (v['bullets'] is List
                          ? v['bullets'] as List
                          : const []))
                    Text('• $b', style: AppText.bodyMedium),
                ],
              ),
            ),
        ];
    }
    return const [];
  }

  String? get _beforeAbout {
    final about = before?['about'];
    return about is Map ? (about['text'] ?? '').toString() : null;
  }

  String _languageText(Map<String, dynamic> l) {
    final level = (l['level'] ?? '').toString();
    final lang = (l['language'] ?? '').toString();
    return level.isEmpty ? lang : '$lang · $level';
  }

  Widget _skills(List<Map<String, dynamic>> items) {
    final skillChanged = changedKeys.contains('skill');
    final beforeSkills = _items(before);
    final removed = skillChanged
        ? beforeSkills.where(
            (o) => !items.any((s) => s['skill_name'] == o['skill_name']),
          )
        : const <Map<String, dynamic>>[];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final s in items)
          _Chip(
            highlighted:
                skillChanged &&
                beforeSkills.isNotEmpty &&
                !beforeSkills.any((o) => o['skill_name'] == s['skill_name']),
            child: Text('${s['skill_name']}', style: AppText.bodyMedium),
          ),
        for (final s in removed)
          _Chip(
            child: Text(
              '${s['skill_name']}',
              style: AppText.bodyMedium.copyWith(
                decoration: TextDecoration.lineThrough,
                color: AppColors.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _entry(Map<String, dynamic> entry) {
    final isChanged = changedKeys.contains('$section:${entry['id']}');
    final previous = isChanged
        ? _items(before).where((o) => o['id'] == entry['id']).firstOrNull
        : null;
    final now = entryTexts(section, entry);
    final old = previous == null ? null : entryTexts(section, previous);
    final heading = now.heading.isEmpty
        ? (section == 'experience' ? 'Untitled role' : 'Untitled entry')
        : now.heading;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: isChanged
          ? BoxDecoration(
              color: AppColors.successTint.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.field),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DiffText(
            text: heading,
            original: old == null
                ? null
                : (old.heading.isEmpty ? 'Untitled' : old.heading),
            style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          if (now.meta.isNotEmpty || (old?.meta.isNotEmpty ?? false))
            DiffText(
              text: now.meta,
              original: old?.meta,
              style: AppText.bodySmall,
            ),
          if (now.text.isNotEmpty || (old?.text.isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: DiffText(text: now.text, original: old?.text),
            ),
          if (onEdit != null)
            Align(
              alignment: Alignment.centerRight,
              child: _EditLink(
                label: 'Edit $heading',
                onTap: () => onEdit!(section, entry),
              ),
            ),
        ],
      ),
    );
  }
}

class _EditLink extends StatelessWidget {
  const _EditLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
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
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.child, this.highlighted = false});

  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: highlighted ? AppColors.successTint : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}
