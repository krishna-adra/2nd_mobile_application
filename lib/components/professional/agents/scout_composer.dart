import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../store/professional/scout_store.dart';
import 'chat_input_bar.dart';
import 'profile_toggle.dart';

const double _kButtonHeight = 52;
const double _kMinBottom = 16;

/// Bottom area of the Job Scout chat: the profile switch, runs left and the
/// message field; after a search it offers "repeat" or "start a new one".
class ScoutComposer extends StatefulWidget {
  const ScoutComposer({
    super.key,
    required this.onRunSearch,
    required this.onStartNew,
  });

  final VoidCallback onRunSearch;
  final VoidCallback onStartNew;

  @override
  State<ScoutComposer> createState() => _ScoutComposerState();
}

class _ScoutComposerState extends State<ScoutComposer> {
  final TextEditingController _controller = TextEditingController();
  bool _hasError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSend(ScoutStore store) async {
    if (store.isReadyToSearch) {
      widget.onRunSearch();
      return;
    }
    final text = _controller.text;
    final accepted = await store.sendMessage(text);
    if (!mounted) return;
    setState(() => _hasError = !accepted);
    if (accepted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutStore>();
    final outOfRuns = store.remainingRuns == 0;
    final finished = store.chatCompleted || store.searchTimedOut;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: _kMinBottom),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RunsRow(store: store),
              const SizedBox(height: AppSpacing.sm),
              if (finished)
                ..._finishedActions(store, outOfRuns)
              else
                ChatInputBar(
                  controller: _controller,
                  hint: 'Describe the job you want…',
                  onSend: () => _handleSend(store),
                  sendColor: AppColors.action,
                  enabled:
                      (!outOfRuns || store.showJobs) &&
                      !store.isBotTyping &&
                      !store.isConfirmPending,
                  readOnly: store.isReadyToSearch,
                  hasError: _hasError,
                  isSquare: true,
                  isBusy: store.isSearching,
                  sendIcon: store.isReadyToSearch
                      ? AppIcons.forward
                      : AppIcons.send,
                  sendLabel: store.isReadyToSearch ? 'Run search' : 'Send',
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _finishedActions(ScoutStore store, bool outOfRuns) => [
    _ComposerButton(
      label: store.searchTimedOut ? 'Re-run the search?' : 'Start a new one',
      filled: true,
      onTap: store.searchTimedOut
          ? (outOfRuns ? null : widget.onRunSearch)
          : (outOfRuns ? null : widget.onStartNew),
    ),
    if (store.searchTimedOut) ...[
      const SizedBox(height: AppSpacing.xs),
      _ComposerButton(
        label: 'Start a new one',
        filled: false,
        onTap: widget.onStartNew,
      ),
    ],
  ];
}

class _RunsRow extends StatelessWidget {
  const _RunsRow({required this.store});

  final ScoutStore store;

  @override
  Widget build(BuildContext context) {
    final runs = store.remainingRuns;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: ProfileToggle(
              label: 'Use my profile',
              value: store.useProfile,
              onChanged: store.setUseProfile,
            ),
          ),
        ),
        Text(
          '$runs ${runs == 1 ? 'run' : 'runs'} left today',
          style: AppText.bodySmall,
        ),
      ],
    );
  }
}

class _ComposerButton extends StatelessWidget {
  const _ComposerButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: filled
          ? (enabled
                ? AppColors.action
                : AppColors.action.withValues(alpha: 0.55))
          : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.buttonRadius,
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.borderStrong, width: 1.5),
      ),
      child: InkWell(
        borderRadius: AppRadius.buttonRadius,
        onTap: onTap,
        child: SizedBox(
          height: _kButtonHeight,
          child: Center(
            child: Text(
              label,
              style: AppText.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: filled ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
