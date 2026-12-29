// Validation and payload for editing a profile section from the Resume
// Builder panel (web: `validate/resume_builder.js`).

final RegExp _urlPattern = RegExp(r'^https?://\S+\.\S+$', caseSensitive: false);

/// Errors by field name, empty when the values are valid. [values] holds the
/// form fields (`job_title`, `start_date` as `YYYY-MM`, `rows`, ...).
Map<String, String> validateResumeEdit(
  String section,
  Map<String, dynamic> values,
) {
  final errors = <String, String>{};
  String s(String key) => (values[key] ?? '').toString().trim();
  final ongoing = section == 'experience'
      ? values['is_currently_working'] == true
      : values['is_pursuing'] == true;
  final badDates =
      !ongoing &&
      s('start_date').isNotEmpty &&
      s('end_date').isNotEmpty &&
      s('end_date').compareTo(s('start_date')) < 0;
  if (section == 'experience') {
    if (s('job_title').isEmpty) errors['job_title'] = 'Job title is required';
    if (s('company_name').isEmpty) {
      errors['company_name'] = 'Company name is required';
    }
  }
  if (section == 'education' && s('degree_level').isEmpty) {
    errors['degree_level'] = 'Degree / certificate / course name is required';
  }
  final type = s('education_type');
  final isCertificate =
      section == 'education' && type.isNotEmpty && type != 'Degree';
  if ((section == 'experience' || section == 'education') &&
      badDates &&
      !isCertificate) {
    errors['end_date'] = "End date can't be before the start date";
  }
  if (isCertificate &&
      values['is_pursuing'] != true &&
      s('end_date').isNotEmpty &&
      s('expiry_date').isNotEmpty &&
      s('expiry_date').compareTo(s('end_date')) < 0) {
    errors['expiry_date'] = "The expiry date can't be before the issue date";
  }
  if (section == 'social_links') {
    final rows = (values['rows'] as List?) ?? const [];
    final bad = rows.any((r) {
      final url = ((r as Map)['url'] ?? '').toString().trim();
      return url.isNotEmpty && !_urlPattern.hasMatch(url);
    });
    if (bad)
      errors['rows'] = 'Enter valid links starting with http:// or https://';
  }
  return errors;
}

/// The initial form values for [section] (web `edit_form_values`).
Map<String, dynamic> resumeEditValues(
  String section,
  Map<String, dynamic>? entry,
  Map<String, dynamic> profile,
) {
  String month(Object? v) =>
      RegExp(r'^\d{4}-\d{2}$').hasMatch('${v ?? ''}') ? '$v' : '';
  switch (section) {
    case 'about':
      final about = profile['about'];
      return {'text': about is Map ? (about['text'] ?? '').toString() : ''};
    case 'preferences':
      return {'text': (profile['preferences'] ?? '').toString()};
    case 'skill':
      return {
        'skills': ((profile['skills'] as List?) ?? const [])
            .map((s) => (s as Map)['skill_name'])
            .join(', '),
      };
    case 'languages':
      return {
        'rows': [
          for (final l in ((profile['languages'] as List?) ?? const []))
            {
              'id': (l as Map)['id'],
              'language': l['language'] ?? '',
              'level': l['level'] ?? '',
            },
        ],
      };
    case 'social_links':
      return {
        'rows': [
          for (final l in ((profile['social_links'] as List?) ?? const []))
            {
              'id': (l as Map)['id'],
              'title': l['title'] ?? '',
              'url': l['url'] ?? '',
            },
        ],
      };
    case 'experience':
      return {
        'id': entry?['id'],
        'job_title': entry?['job_title'] ?? '',
        'company_name': entry?['company_name'] ?? '',
        'job_location': entry?['job_location'] ?? '',
        'start_date': month(entry?['start_date']),
        'end_date': month(entry?['end_date']),
        'is_currently_working': entry?['is_currently_working'] == true,
        'job_description': entry?['job_description'] ?? '',
      };
    default:
      return {
        'id': entry?['id'],
        'education_type': entry?['education_type'] ?? 'Degree',
        'degree_level': entry?['degree_level'] ?? '',
        'specialisation': entry?['specialisation'] ?? '',
        'institute_name': entry?['institute_name'] ?? '',
        'institute_location': entry?['institute_location'] ?? '',
        'start_date': month(entry?['start_date']),
        'end_date': month(entry?['end_date']),
        'expiry_date': month(entry?['expiry_date']),
        'is_pursuing': entry?['is_pursuing'] == true,
      };
  }
}

/// The body for `/resume_agent/profile/update` (web `resume_builder_edit_payload`).
Map<String, dynamic> resumeEditPayload(
  String section,
  Map<String, dynamic> values,
  Map<String, dynamic> profile,
) {
  if (section == 'about' || section == 'preferences') {
    return {
      'section': section,
      'data': {'text': (values['text'] ?? '').toString()},
    };
  }
  if (section == 'languages') {
    final rows = ((values['rows'] as List?) ?? const [])
        .cast<Map>()
        .where((r) => (r['language'] ?? '').toString().trim().isNotEmpty)
        .toList();
    final keptIds = rows.map((r) => r['id']).where((id) => id != null).toList();
    return {
      'section': section,
      'data': {
        'add': [
          for (final r in rows)
            {
              'language': r['language'].toString().trim(),
              'level': (r['level'] ?? '').toString(),
            },
        ],
        'remove_ids': [
          for (final l in ((profile['languages'] as List?) ?? const []))
            if (!keptIds.contains((l as Map)['id'])) l['id'],
        ],
      },
    };
  }
  if (section == 'social_links') {
    return {
      'section': section,
      'data': {
        // Links are replaced as a whole: remove every saved link, then add the edited list.
        'remove_ids': [
          for (final l in ((profile['social_links'] as List?) ?? const []))
            (l as Map)['id'],
        ],
        'add': [
          for (final r in ((values['rows'] as List?) ?? const []).cast<Map>())
            if ((r['url'] ?? '').toString().trim().isNotEmpty)
              {
                'title': (r['title'] ?? '').toString().trim().isEmpty
                    ? 'Link'
                    : r['title'].toString().trim(),
                'url': r['url'].toString().trim(),
              },
        ],
      },
    };
  }
  if (section == 'skill') {
    final wanted = (values['skills'] ?? '')
        .toString()
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final current = ((profile['skills'] as List?) ?? const [])
        .map((s) => (s as Map)['skill_name'].toString())
        .toList();
    final lower = wanted.map((s) => s.toLowerCase()).toList();
    return {
      'section': section,
      // Re-sending current skills also marks any unconfirmed ones as confirmed.
      'data': {
        'add': wanted,
        'remove': current
            .where((s) => !lower.contains(s.toLowerCase()))
            .toList(),
      },
    };
  }
  final data = Map<String, dynamic>.from(values);
  if (section == 'experience' && data['is_currently_working'] == true) {
    data['end_date'] = 'Present';
  }
  // Only a certificate or course has an expiry date; while pursuing there is none.
  if (section == 'education' &&
      (data['education_type'] == 'Degree' || data['is_pursuing'] == true)) {
    data['expiry_date'] = '';
  }
  return {'section': section, 'data': data};
}
