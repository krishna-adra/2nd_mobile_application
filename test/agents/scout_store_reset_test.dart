import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/professional/agents/job_scout_screen.dart';
import 'package:second_careers/models/professional/scout_search.dart';
import 'package:second_careers/services/professional/scout_service.dart';
import 'package:second_careers/store/professional/scout_store.dart';

class _FakeScoutService implements ScoutService {
  Completer<ScoutChatTurn>? pendingStep;
  int inits = 0;

  @override
  Future<ScoutUsage> fetchUsage() async => const ScoutUsage(remaining: 3, resetAt: '');

  @override
  Future<ScoutChatTurn> chat({required String flag, String sessionId = '', String message = ''}) {
    if (flag == 'init') {
      inits++;
      return Future.value(ScoutChatTurn(message: 'Hi, what role?', isComplete: false, sessionId: 's$inits'));
    }
    return (pendingStep = Completer<ScoutChatTurn>()).future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('reset returns to the greeting state and ignores an in-flight reply', () async {
    final service = _FakeScoutService();
    final store = ScoutStore(service);
    await store.start();
    store.setUseProfile(true);
    final sending = store.sendMessage('Engineer jobs');
    await Future<void>.delayed(Duration.zero);
    expect(store.isBotTyping, isTrue);
    expect(store.messages.length, 2);

    store.reset();
    expect(store.messages, isEmpty);
    expect(store.isBotTyping, isFalse);
    expect(store.useProfile, isFalse);

    service.pendingStep!.complete(const ScoutChatTurn(message: 'late reply', isComplete: true, sessionId: 's1'));
    await sending;
    expect(store.messages, isEmpty);
    expect(store.isReadyToSearch, isFalse);

    await store.start();
    expect(store.messages.map((m) => m.text), ['Hi, what role?']);
    expect(service.inits, 2);
  });

  testWidgets('leaving the Job Scout screen clears the conversation', (tester) async {
    final service = _FakeScoutService();
    final store = ScoutStore(service);
    await tester.pumpWidget(
      ChangeNotifierProvider<ScoutStore>.value(
        value: store,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const JobScoutScreen())),
              child: const Text('Open scout'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open scout'));
    await tester.pumpAndSettle();
    expect(store.messages.length, 1);

    unawaited(store.sendMessage('Engineer jobs'));
    await tester.pump();
    expect(store.messages.length, 2);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(store.messages, isEmpty);

    service.pendingStep!.complete(const ScoutChatTurn(message: 'late reply', isComplete: false, sessionId: 's1'));
    await tester.pump();
    expect(store.messages, isEmpty);

    await tester.tap(find.text('Open scout'));
    await tester.pumpAndSettle();
    expect(store.messages.map((m) => m.text), ['Hi, what role?']);
  });
}
