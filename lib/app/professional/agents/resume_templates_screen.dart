import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/agents/resume/resume_button.dart';
import '../../../components/professional/agents/resume/resume_page_images.dart';
import '../../../json/professional/resume_builder_json.dart';
import '../../../models/professional/resume_builder/resume_agent_reply.dart';
import '../../../store/professional/resume_builder_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// What the template picker is for: the general resume (the look is saved and
/// the resume is created) or a customised resume (the look is handed back).
enum ResumeTemplateMode { finish, tailor }

/// Arguments of [ResumeTemplatesScreen]; the screen pops with the chosen
/// template key (after saving it in [ResumeTemplateMode.finish]).
class ResumeTemplatesArgs {
  const ResumeTemplatesArgs({
    required this.mode,
    required this.templates,
    required this.value,
    this.versionId = '',
  });

  final ResumeTemplateMode mode;
  final List<ResumeTemplate> templates;
  final String value;
  final String versionId;
}

/// The resume looks, shown right before "Finish and download" with the user's
/// own resume in each look (the sample images are only a fallback): swipe
/// between looks, tap one to see every page, and one Download button for the
/// marked look (web `Resume_builder_template_picker`).
class ResumeTemplatesScreen extends StatefulWidget {
  const ResumeTemplatesScreen({super.key, required this.args});

  final ResumeTemplatesArgs args;

  @override
  State<ResumeTemplatesScreen> createState() => _ResumeTemplatesScreenState();
}

class _ResumeTemplatesScreenState extends State<ResumeTemplatesScreen> {
  late final Future<ResumeBuilderJson> _data = ResumeBuilderJson.load();
  Map<String, ResumeLookPreview> _previews = const {};
  bool _loading = true;
  bool _saving = false;
  bool _showAll = false;
  late String _chosen = widget.args.value;
  String _zoom = '';
  int _page = 0;
  final PageController _pager = PageController();

  bool get _isTailor => widget.args.mode == ResumeTemplateMode.tailor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPreviews());
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _loadPreviews() async {
    final store = context.read<ResumeBuilderStore>();
    final previews = _isTailor
        ? await store.tailorService.previews(widget.args.versionId)
        : await store.builder.templatePreviews();
    if (!mounted) return;
    setState(() {
      _previews = previews;
      _loading = false;
    });
  }

  Future<void> _download() async {
    if (_isTailor) {
      Navigator.of(context).pop(_chosen);
      return;
    }
    setState(() => _saving = true);
    final ok = await context.read<ResumeBuilderStore>().saveTemplate(_chosen);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(_chosen);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(_zoom.isEmpty ? 'Choose a template' : 'Template'),
        leading: BackButton(
          onPressed: () {
            if (_zoom.isNotEmpty) {
              setState(() => _zoom = '');
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<ResumeBuilderJson>(
          future: _data,
          builder: (context, snap) {
            final data = snap.data;
            if (data == null || _loading) return _loadingView();
            return _zoom.isNotEmpty ? _zoomView(data) : _list(data);
          },
        ),
      ),
    );
  }

  Widget _loadingView() => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 12),
        Text(
          'Preparing your resume in each look...',
          style: AppText.bodyMedium,
        ),
      ],
    ),
  );

  List<ResumeTemplate> _visible(ResumeBuilderJson data) => _showAll
      ? widget.args.templates
      : widget.args.templates.take(data.defaultTemplateCount).toList();

  Widget _list(ResumeBuilderJson data) {
    final templates = _visible(data);
    final hidden = widget.args.templates.length - data.defaultTemplateCount;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.xs,
            AppSpacing.gutter,
            0,
          ),
          child: Text(
            '${data.templatesIntro}${_saving ? ' Creating your resume...' : ''}',
            style: AppText.bodySmall,
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pager,
            itemCount: templates.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => _card(templates[i], data),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${templates.isEmpty ? 0 : _page + 1} of ${templates.length}',
              style: AppText.bodySmall,
            ),
            if (hidden > 0)
              TextButton(
                onPressed: () => setState(() {
                  _showAll = !_showAll;
                  _page = 0;
                  if (_pager.hasClients) _pager.jumpToPage(0);
                }),
                child: Text(
                  _showAll
                      ? 'Show fewer templates'
                      : 'See more templates ($hidden)',
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: SizedBox(
            width: double.infinity,
            child: ResumeButton(
              label: _isTailor
                  ? 'Download Customised Resume'
                  : 'Download Resume',
              isPrimary: true,
              isBusy: _saving,
              onPressed: _chosen.isEmpty ? null : _download,
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(ResumeTemplate template, ResumeBuilderJson data) {
    final preview = _previews[template.key];
    final selected = template.key == _chosen;
    final recommended = data.recommendedTemplates.contains(template.key);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _zoom = template.key),
            child: Semantics(
              button: true,
              label: 'See the ${template.name} look full size',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: selected ? AppColors.success : AppColors.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: ResumeImage(
                  source: preview?.image ?? '',
                  label: '${template.name} resume layout',
                  fallback: Container(
                    height: 200,
                    alignment: Alignment.center,
                    color: AppColors.surface,
                    child: Text(
                      '${template.name} look',
                      style: AppText.bodyMedium,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            (preview?.pages ?? 0) > 1
                ? 'Tap to see all pages'
                : 'Tap to enlarge',
            style: AppText.bodySmall,
          ),
          if (recommended)
            Text(
              'Recommended for you',
              style: AppText.bodySmall.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          Text(
            '${template.name}${(preview?.pages ?? 0) > 0 ? ' · ${preview!.pages} page${preview.pages > 1 ? 's' : ''}' : ''}',
            style: AppText.titleSmall,
          ),
          Text(template.description, style: AppText.bodyMedium),
          const SizedBox(height: 8),
          if (selected)
            Text(
              '✓ Selected',
              style: AppText.bodyLarge.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w800,
              ),
            )
          else
            ResumeButton(
              label: 'Select this template',
              onPressed: () => setState(() => _chosen = template.key),
            ),
        ],
      ),
    );
  }

  Widget _zoomView(ResumeBuilderJson data) {
    final template = widget.args.templates.firstWhere(
      (t) => t.key == _zoom,
      orElse: () => widget.args.templates.first,
    );
    final preview = _previews[template.key];
    final images = (preview?.images.isNotEmpty ?? false)
        ? preview!.images
        : [preview?.image ?? ''];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        Text('${template.name} template', style: AppText.titleMedium),
        const SizedBox(height: 8),
        if (template.key == _chosen)
          Text(
            '✓ Selected',
            style: AppText.bodyLarge.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w800,
            ),
          )
        else
          ResumeButton(
            label: 'Select this template',
            isPrimary: true,
            onPressed: () => setState(() {
              _chosen = template.key;
              _zoom = '';
            }),
          ),
        const SizedBox(height: 12),
        for (var i = 0; i < images.length; i++) ...[
          if (images.length > 1)
            Text('Page ${i + 1} of ${images.length}', style: AppText.bodySmall),
          ResumeImage(
            source: images[i],
            label: '${template.name} resume layout, page ${i + 1}',
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
