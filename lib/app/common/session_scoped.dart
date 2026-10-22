import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../store/common/session_store.dart';

/// A store that is rebuilt from scratch whenever the signed-in session changes
/// (sign-out), so one user's data can never show for the next.
ChangeNotifierProxyProvider<SessionStore, T>
sessionScoped<T extends ChangeNotifier>(T Function(BuildContext) build) {
  var epoch = -1;
  return ChangeNotifierProxyProvider<SessionStore, T>(
    create: (context) {
      epoch = context.read<SessionStore>().epoch;
      return build(context);
    },
    update: (context, session, previous) {
      if (previous != null && session.epoch == epoch) return previous;
      epoch = session.epoch;
      return build(context);
    },
  );
}
