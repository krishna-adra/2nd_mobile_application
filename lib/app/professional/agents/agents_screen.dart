import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/agents/agent_card.dart';
import '../../../components/professional/agents/agents_tab_skeleton.dart';
import '../../../components/professional/learn/learn_header.dart';
import '../../../json/professional/agents_json.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/professional/resume_builder_store.dart';
import '../../../store/professional/scout_store.dart';
import 'agents_routes.dart';

const double _kListBottomPadding = 88; // leaves room for the Navi button
const String _kTagline = 'AI that works for your career';
const String _kTitle = '2C Agents';
const String _kResumeBuilderImage = 'agent_two';

/// Agents tab: the list of 2C agents. Logs a visit each time the tab is opened.
class AgentsScreen extends StatefulWidget {
  const AgentsScreen({super.key});

  @override
  State<AgentsScreen> createState() => _AgentsScreenState();
}

class _AgentsScreenState extends State<AgentsScreen> {
  late final Future<AgentsJson> _data = AgentsJson.load();
  bool _wasActive = false;

  void _logVisitWhenOpened({required bool isActive}) {
    if (isActive && !_wasActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ScoutStore>().logTabVisit();
      });
    }
    if (!isActive && _wasActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ScoutStore>().reset();
      });
    }
    _wasActive = isActive;
  }

  void _handleAgentPressed(AgentInfo info) {
    if (info.image == _kResumeBuilderImage) {
      // web: the link is tracked as the `get_started` Navi event.
      unawaited(
        context.read<ResumeBuilderStore>().builder.track('get_started', {
          'source': '2c_agents_page',
        }),
      );
      Navigator.pushNamed(context, AgentsRoutes.resumeBuilder);
    } else {
      Navigator.pushNamed(context, AgentsRoutes.jobScout);
    }
  }

  @override
  Widget build(BuildContext context) {
    _logVisitWhenOpened(
      isActive: context.select<NavStore, bool>(
        (nav) => nav.tab == MainTab.agents,
      ),
    );
    return ColoredBox(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LearnHeader(eyebrow: _kTagline, title: _kTitle),
            Expanded(
              child: _AgentList(future: _data, onPressed: _handleAgentPressed),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgentList extends StatelessWidget {
  const _AgentList({required this.future, required this.onPressed});

  final Future<AgentsJson> future;
  final ValueChanged<AgentInfo> onPressed;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AgentsJson>(
      future: future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const AgentsTabSkeleton();
        final agents = data.agents;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.xs,
            AppSpacing.gutter,
            _kListBottomPadding,
          ),
          itemCount: agents.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, i) =>
              AgentCard(info: agents[i], onPressed: () => onPressed(agents[i])),
        );
      },
    );
  }
}
