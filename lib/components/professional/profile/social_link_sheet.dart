import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/professional/profile_entries.dart';
import '../../../store/professional/profile_store.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/profile_validators.dart';
import '../../../validate/common/validators.dart';
import 'profile_sheet.dart';
import 'profile_text_field.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

/// Add or edit one social link (web `professional_profile_social_media_links_edit`).
class SocialLinkSheet extends StatefulWidget {
  const SocialLinkSheet({super.key, this.link});

  final SocialLink? link;

  @override
  State<SocialLinkSheet> createState() => _SocialLinkSheetState();
}

class _SocialLinkSheetState extends State<SocialLinkSheet> {
  late final _title = TextEditingController(text: widget.link?.title);
  late final _url = TextEditingController(text: widget.link?.url);
  FormErrors _errors = const {};
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errors = validateSocialLink(title: _title.text, url: _url.text);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    setState(() => _busy = true);
    final link = widget.link;
    final error = await context.read<ProfileStore>().saveSocialLink({
      'title': _title.text.trim(),
      'url': _url.text.trim(),
      if (link != null) ...{'id': link.id, 'link_id': link.id},
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (error == null) {
      Navigator.pop(context);
    } else {
      showToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSheet(
      title: widget.link == null ? 'Add social link' : 'Edit social link',
      footer: SheetFooter(
        primaryLabel: 'Save',
        onPrimary: _save,
        isBusy: _busy,
      ),
      children: [
        ProfileTextField(
          controller: _title,
          label: 'Social media',
          requirement: FieldRequirement.required,
          hint: 'LinkedIn, website',
          errorText: _errors['title'],
          textCapitalization: TextCapitalization.words,
        ),
        ProfileTextField(
          controller: _url,
          label: 'URL',
          requirement: FieldRequirement.required,
          hint: 'https://',
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          errorText: _errors['url'],
        ),
      ],
    );
  }
}
