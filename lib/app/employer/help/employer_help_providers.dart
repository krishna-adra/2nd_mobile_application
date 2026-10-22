import 'package:provider/single_child_widget.dart';

import '../../../services/api/api_client.dart';

/// Providers for Employer Help (help videos). Add stores with `sessionScoped(...)`
/// so they are rebuilt on every sign-out; the registry in
/// `employer_provider_registry.dart` already spreads this list.
List<SingleChildWidget> employerHelpProviders(ApiClient api) => const [];
