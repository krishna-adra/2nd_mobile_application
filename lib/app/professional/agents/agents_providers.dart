import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';
import '../../../services/professional/chatbot_service.dart';
import '../../../services/professional/resume_builder_service.dart';
import '../../../services/professional/resume_conversations_service.dart';
import '../../../services/professional/resume_tailor_service.dart';
import '../../../services/professional/scout_service.dart';
import '../../../store/professional/chatbot_store.dart';
import '../../../store/professional/resume_builder_store.dart';
import '../../../store/professional/scout_archive_store.dart';
import '../../../store/professional/scout_store.dart';
import '../../common/session_scoped.dart';

/// Providers for Agents (Job Scout) and Navi.
List<SingleChildWidget> agentsProviders(ApiClient api) {
  final scout = ScoutService(api);
  return [
    sessionScoped((_) => ScoutStore(scout)),
    sessionScoped((_) => ScoutArchiveStore(scout)),
    sessionScoped((_) => ChatbotStore(ChatbotService(api))),
    sessionScoped(
      (_) => ResumeBuilderStore(
        ResumeBuilderService(api),
        ResumeConversationsService(api),
        ResumeTailorService(api),
      ),
    ),
  ];
}
