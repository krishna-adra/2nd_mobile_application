import '../../common/json_read.dart';

/// Pure helpers behind the Resume Builder "Compare" view (web:
/// `resumeBuilderHelpers.js`): what changed between the profile saved on the
/// Profile page and the one Navi built, and the word diff shown for it.

/// How one word of the current text relates to the original.
enum DiffKind { same, added, removed }

/// A run of text in a word diff.
class DiffPart {
  const DiffPart(this.text, this.kind);

  final String text;
  final DiffKind kind;

  DiffPart copyWith({String? text}) => DiffPart(text ?? this.text, kind);

  @override
  bool operator ==(Object other) =>
      other is DiffPart && other.text == text && other.kind == kind;

  @override
  int get hashCode => Object.hash(text, kind);

  @override
  String toString() => '${kind.name}("$text")';
}

final RegExp _tokenPattern = RegExp(r'\s+|\S+');
final RegExp _spacePattern = RegExp(r'^\s+$');
final RegExp _whitespace = RegExp(r'\s+');

bool _isSpace(String token) => _spacePattern.hasMatch(token);

List<String> _tokens(String text) =>
    _tokenPattern.allMatches(text).map((m) => m.group(0)!).toList();

/// The current text split into words and spaces, each typed [DiffKind.same],
/// [DiffKind.added] (not in the original) or [DiffKind.removed] (only in the
/// original). Words are matched by the longest common run, so a reworded
/// sentence marks only the words that differ.
List<DiffPart> diffWords(String original, String current) {
  final oldWords = _tokens(original).where((t) => !_isSpace(t)).toList();
  final tokens = _tokens(current);
  final words = tokens.where((t) => !_isSpace(t)).toList();
  final table = List.generate(
    oldWords.length + 1,
    (_) => List<int>.filled(words.length + 1, 0),
  );
  for (var i = oldWords.length - 1; i >= 0; i--) {
    for (var j = words.length - 1; j >= 0; j--) {
      table[i][j] = oldWords[i] == words[j]
          ? table[i + 1][j + 1] + 1
          : (table[i + 1][j] >= table[i][j + 1]
                ? table[i + 1][j]
                : table[i][j + 1]);
    }
  }
  final kept = <int>{};
  final removedBefore = <int, List<String>>{};
  var i = 0;
  var j = 0;
  while (i < oldWords.length && j < words.length) {
    if (oldWords[i] == words[j]) {
      kept.add(j);
      i++;
      j++;
    } else if (table[i + 1][j] >= table[i][j + 1]) {
      (removedBefore[j] ??= []).add(oldWords[i]);
      i++;
    } else {
      j++;
    }
  }
  final removedAfter = oldWords.sublist(i);
  final parts = <DiffPart>[];
  var wordIndex = -1;
  for (final token in tokens) {
    if (_isSpace(token)) {
      parts.add(DiffPart(token, DiffKind.same));
      continue;
    }
    wordIndex++;
    for (final word in removedBefore[wordIndex] ?? const <String>[]) {
      parts
        ..add(DiffPart(word, DiffKind.removed))
        ..add(const DiffPart(' ', DiffKind.same));
    }
    parts.add(
      DiffPart(
        token,
        kept.contains(wordIndex) ? DiffKind.same : DiffKind.added,
      ),
    );
  }
  for (final word in removedAfter) {
    parts
      ..add(const DiffPart(' ', DiffKind.same))
      ..add(DiffPart(word, DiffKind.removed));
  }
  return parts;
}

/// Joins neighbouring added (or removed) words, and the spaces between them,
/// into one run so a changed phrase reads as one block (web `group_parts`).
List<DiffPart> groupDiffParts(List<DiffPart> parts) {
  final groups = <DiffPart>[];
  for (final part in parts) {
    final last = groups.isEmpty ? null : groups.last;
    final beforeLast = groups.length < 2 ? null : groups[groups.length - 2];
    if (part.kind != DiffKind.same && last?.kind == part.kind) {
      groups[groups.length - 1] = last!.copyWith(text: last.text + part.text);
    } else if (part.kind != DiffKind.same &&
        last?.kind == DiffKind.same &&
        _spacePattern.hasMatch(last!.text) &&
        beforeLast?.kind == part.kind) {
      final merged = beforeLast!.copyWith(
        text: beforeLast.text + last.text + part.text,
      );
      groups
        ..removeLast()
        ..[groups.length - 1] = merged;
    } else if (part.kind == DiffKind.same && last?.kind == DiffKind.same) {
      groups[groups.length - 1] = last!.copyWith(text: last.text + part.text);
    } else {
      groups.add(part);
    }
  }
  return groups;
}

// ---- Dates -----------------------------------------------------------

const List<String> _kMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

final RegExp _monthPattern = RegExp(r'^\d{4}-\d{2}$');
final RegExp _yearPattern = RegExp(r'^\d{4}$');
final RegExp _presentPattern = RegExp(
  r'^(present|current|ongoing|now|till date|to date)$',
  caseSensitive: false,
);
final RegExp _namedMonth = RegExp(r'^([A-Za-z]{3,9})\.?,?\s+(\d{4})$');

/// "2023-06" -> "Jun 2023"; "Present" and "2023" are returned as they are.
String formatMonth(String value) {
  final m = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value);
  if (m == null) return value;
  final month = int.parse(m.group(2)!);
  if (month < 1 || month > 12) return value;
  return '${_kMonths[month - 1]} ${m.group(1)}';
}

/// "Jun 2023 – Present".
String formatRange(String start, String end) => [
  formatMonth(start),
  formatMonth(end),
].where((s) => s.isNotEmpty).join(' – ');

/// "Jan 2020" + 2020 or "2020-01" -> "2020-01"; a year alone stays "2020";
/// "Present" stays "Present"; anything else is returned as it is.
String monthValue(String date, [String year = '']) {
  final value = date.trim();
  if (_monthPattern.hasMatch(value)) return value;
  if (_presentPattern.hasMatch(value)) return 'Present';
  if (!RegExp(r'\d').hasMatch(value)) return value;
  final named = _namedMonth.firstMatch(value);
  if (named != null) {
    final index = _kMonths.indexWhere(
      (m) => named.group(1)!.toLowerCase().startsWith(m.toLowerCase()),
    );
    if (index >= 0) {
      return '${named.group(2)}-${(index + 1).toString().padLeft(2, '0')}';
    }
  }
  if (_yearPattern.hasMatch(value)) return value;
  return value.isEmpty ? year : value;
}

Map<String, dynamic> _withMonths(Map<String, dynamic> item) => {
  ...item,
  'start_date': monthValue(
    (item['start_date'] ?? '').toString(),
    (item['start_year'] ?? '').toString(),
  ),
  'end_date': monthValue(
    (item['end_date'] ?? '').toString(),
    (item['end_year'] ?? '').toString(),
  ),
};

// ---- Profile shape ------------------------------------------------------

/// The profile as saved on the Profile page (`/professional_profile_dashboard`
/// data), in the shape of the Resume Builder profile. The headline,
/// volunteering and career breaks are not saved there, so they are left out
/// and never compared.
Map<String, dynamic> originalProfileFromDashboard(Map<String, dynamic> data) =>
    {
      'about': {'text': (data['about'] ?? '').toString()},
      'preferences': (data['preferences'] ?? '').toString(),
      'experience': readList(data['experience']).map(_withMonths).toList(),
      'education': readList(data['education']).map(_withMonths).toList(),
      'skills': readList(data['skills']),
      'languages': readList(data['languages'])
          .map(
            (l) => {
              'id': l['id'],
              'language': l['language_known'],
              'level': l['language_level'],
            },
          )
          .toList(),
      'social_links': readList(data['social_link']),
    };

/// Profile section name -> the list's key in the profile map.
const Map<String, String> kProfileListFields = {
  'experience': 'experience',
  'education': 'education',
  'skill': 'skills',
  'languages': 'languages',
  'social_links': 'social_links',
  'volunteering': 'volunteering_activities',
};

const List<String> _kEntrySections = ['experience', 'education'];
const Map<String, List<String>> _kComparedFields = {
  'languages': ['language', 'level'],
  'social_links': ['title', 'url'],
};

/// The words shown for an Experience or Education entry: heading, the line
/// under it, and the description. The Changed badge and the highlighted words
/// both come from these texts, so they always agree.
({String heading, String meta, String text}) entryTexts(
  String section,
  Map<String, dynamic>? entry,
) {
  final item = _withMonths(entry ?? const {});
  String s(String key) => (item[key] ?? '').toString();
  if (section == 'experience') {
    return (
      heading: [
        s('job_title'),
        s('company_name'),
      ].where((v) => v.isNotEmpty).join(' | '),
      meta: [
        formatRange(s('start_date'), s('end_date')),
        s('job_location'),
      ].where((v) => v.isNotEmpty).join(' · '),
      text: s('job_description'),
    );
  }
  final pursuing = item['is_pursuing'] == true;
  final heading = [
    s('degree_level'),
    s('specialisation'),
  ].where((v) => v.isNotEmpty).join(' in ');
  return (
    heading: heading.isNotEmpty ? heading : s('institute_name'),
    meta: [
      s('institute_name'),
      formatRange(s('start_date'), pursuing ? 'Pursuing' : s('end_date')),
      if (s('expiry_date').isNotEmpty)
        'Expires ${formatRange(s('expiry_date'), '')}',
    ].where((v) => v.isNotEmpty).join(' · '),
    text: '',
  );
}

/// A value as it is compared: missing, empty and false are the same, and
/// extra spaces do not count. Any other letter does.
String comparedValue(Object? value) => value == null || value == false
    ? ''
    : value.toString().replaceAll(_whitespace, ' ').trim();

/// What differs between the original and the current version of one entry:
/// `heading` / `meta` / `text` for Experience and Education, field names for
/// the rest.
List<String> changedFields(
  String section,
  Map<String, dynamic> old,
  Map<String, dynamic> item,
) {
  if (_kEntrySections.contains(section)) {
    final from = entryTexts(section, old);
    final to = entryTexts(section, item);
    return [
      if (comparedValue(from.heading) != comparedValue(to.heading)) 'heading',
      if (comparedValue(from.meta) != comparedValue(to.meta)) 'meta',
      if (comparedValue(from.text) != comparedValue(to.text)) 'text',
    ];
  }
  return (_kComparedFields[section] ?? const <String>[])
      .where((f) => comparedValue(old[f]) != comparedValue(item[f]))
      .toList();
}

List<Map<String, dynamic>> _list(Map<String, dynamic>? profile, String key) =>
    readList(profile?[key]);

String _aboutText(Map<String, dynamic>? profile) {
  final about = profile?['about'];
  return about is Map ? (about['text'] ?? '').toString() : '';
}

/// What the Resume Builder changed compared with the original Profile page
/// data: keys such as `experience:12` (one entry), `about` or `skill`. Only
/// the fields both sides have are compared.
List<String> profileChangesFromOriginal(
  Map<String, dynamic>? original,
  Map<String, dynamic>? current,
) {
  if (original == null || current == null) return const [];
  final keys = <String>{};
  if (comparedValue(_aboutText(original)) !=
      comparedValue(_aboutText(current))) {
    keys.add('about');
  }
  if (comparedValue(original['preferences']) !=
      comparedValue(current['preferences'])) {
    keys.add('preferences');
  }
  String skillNames(Map<String, dynamic> p) => (_list(
    p,
    'skills',
  ).map((s) => comparedValue(s['skill_name'])).toList()..sort()).join(',');
  if (skillNames(original) != skillNames(current)) keys.add('skill');
  for (final section in [..._kEntrySections, ..._kComparedFields.keys]) {
    final oldItems = {
      for (final item in _list(original, section)) item['id']: item,
    };
    for (final item in _list(current, section)) {
      final old = oldItems[item['id']];
      if (old == null || changedFields(section, old, item).isNotEmpty) {
        keys.add('$section:${item['id']}');
      }
    }
  }
  return keys.toList();
}

/// A profile section changed when [keys] reports one of its keys, or when
/// items were removed (the keys only report added and edited ones).
bool isSectionChanged(
  String section,
  List<String> keys,
  Map<String, dynamic>? before,
  Map<String, dynamic>? after,
) {
  final hasKey = keys.any((k) => k == section || k.startsWith('$section:'));
  final field = kProfileListFields[section];
  final hasRemoved = field != null && before?[field] is List
      ? (before![field] as List).length != _list(after, field).length
      : false;
  return hasKey || hasRemoved;
}

/// The value sent back as `restore` for "Keep original": the section as it
/// was in the original profile.
Object? originalOfSection(String section, Map<String, dynamic>? before) {
  if (section == 'about') return before?['about'];
  if (section == 'preferences') return before?['preferences'];
  final field = kProfileListFields[section];
  return field == null ? null : before?[field];
}
