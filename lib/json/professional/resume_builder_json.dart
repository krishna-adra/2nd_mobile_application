import 'dart:convert';

import 'package:flutter/services.dart';

/// One section of the customised resume Compare view.
class CompareSectionInfo {
  const CompareSectionInfo({
    required this.key,
    required this.title,
    required this.fields,
    this.profileSection,
    this.profileField,
  });

  factory CompareSectionInfo.fromJson(Map<String, dynamic> json) =>
      CompareSectionInfo(
        key: json['key'] as String,
        title: json['title'] as String,
        fields: List<String>.from(json['fields'] as List),
        profileSection: json['profile_section'] as String?,
        profileField: json['profile_field'] as String?,
      );

  final String key;
  final String title;
  final List<String> fields;

  /// The profile section "Keep original" puts back.
  final String? profileSection;
  final String? profileField;
}

/// Static Resume Builder data from `assets/json/resume_builder.json` (web:
/// `professional_json.resume_builder`).
class ResumeBuilderJson {
  const ResumeBuilderJson(this._data);

  static Future<ResumeBuilderJson>? _cached;

  static Future<ResumeBuilderJson> load() => _cached ??= _read();

  static Future<ResumeBuilderJson> _read() async {
    final raw = await rootBundle.loadString('assets/json/resume_builder.json');
    return ResumeBuilderJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _data;

  String _s(String key) => _data[key] as String;
  List<String> _l(String key) => List<String>.from(_data[key] as List);

  String get title => _s('title');
  String get startTip => _s('start_tip');
  List<String> get acceptedExtensions => _l('accepted_extensions');
  String get uploadTypeError => _s('upload_type_error');
  String get pasteEmptyError => _s('paste_empty_error');
  String get emptyPanel => _s('empty_panel');
  List<String> get months => _l('months');
  List<String> get educationTypes => _l('education_types');
  Map<String, String> get sectionNames =>
      Map<String, String>.from(_data['section_names'] as Map);
  List<String> get panelSections => _l('panel_sections');
  List<CompareSectionInfo> get compareSections =>
      (_data['compare_sections'] as List)
          .map((e) => CompareSectionInfo.fromJson(e as Map<String, dynamic>))
          .toList();
  Map<String, String> get downloadFormats =>
      Map<String, String>.from(_data['download_formats'] as Map);
  Map<String, String> get templateNames =>
      Map<String, String>.from(_data['template_names'] as Map);
  List<String> get recommendedTemplates => _l('recommended_templates');
  int get defaultTemplateCount => _data['default_template_count'] as int;
  String get templatesIntro => _s('templates_intro');
  String get approvalWording => _s('approval_wording');
  String get approvalNote => _s('approval_note');
  List<String> get noticeOptions => _l('notice_options');
  List<String> get currencies => _l('currencies');
  List<String> get payPeriods => _l('pay_periods');
  List<String> get skillLevels => _l('skill_levels');
  List<String> get languageLevels => _l('language_levels');
  int get minJobDescriptionChars => _data['min_job_description_chars'] as int;
  String get tailorLabel => _s('tailor_label');
}
