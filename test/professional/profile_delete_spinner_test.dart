import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/professional/profile/social_links_screen.dart';
import 'package:second_careers/models/professional/profile_data.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_exception.dart';
import 'package:second_careers/services/professional/profile_service.dart';
import 'package:second_careers/store/professional/profile_store.dart';

import '../support/memory_token_storage.dart';

class _FakeService extends ProfileService {
  _FakeService() : super(ApiClient(tokens: MemoryTokenStorage()));

  Completer<void> pending = Completer<void>();
  Object? failure;
  final List<int> deleted = [];

  @override
  Future<ProfileData> fetchProfile() async => ProfileData.fromJson({
        'social_link': [
          for (final id in [1, 2])
            if (!deleted.contains(id)) {'id': id, 'title': 'Link $id', 'url': 'https://example.com/$id'},
        ],
      });

  @override
  Future<void> deleteSocialLink(int id) async {
    await pending.future;
    final error = failure;
    if (error != null) throw error;
    deleted.add(id);
  }
}

Future<(_FakeService, ProfileStore)> _pump(WidgetTester tester) async {
  final service = _FakeService();
  final store = ProfileStore(service);
  await store.refresh();
  await tester.pumpWidget(
    ChangeNotifierProvider<ProfileStore>.value(value: store, child: const MaterialApp(home: SocialLinksScreen())),
  );
  return (service, store);
}

void main() {
  testWidgets('delete spinner shows on the tapped row only, then the row goes away', (tester) async {
    final (service, store) = await _pump(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.byTooltip('Delete Link 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pump();

    expect(store.isBusy(ProfileBusyKeys.social(1)), isTrue);
    expect(store.isBusy(ProfileBusyKeys.social(2)), isFalse);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byTooltip('Deleting'), findsOneWidget);
    expect(find.byTooltip('Delete Link 2'), findsOneWidget);
    expect(find.byTooltip('Edit Link 1'), findsOneWidget);

    service.pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Link 1'), findsNothing);
    expect(find.text('Link 2'), findsOneWidget);
  });

  testWidgets('a failed delete restores the icon and shows the error toast', (tester) async {
    final (service, _) = await _pump(tester);
    service.failure = const ApiException('Could not delete');
    await tester.tap(find.byTooltip('Delete Link 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    service.pending.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byTooltip('Delete Link 2'), findsOneWidget);
    expect(find.text('Could not delete'), findsOneWidget);
  });

  test('a second delete for the same id while one runs is ignored', () async {
    final service = _FakeService();
    final store = ProfileStore(service);
    final first = store.deleteSocialLink(1);
    final second = await store.deleteSocialLink(1);
    expect(second, isNull);
    expect(service.deleted, isEmpty);
    service.pending.complete();
    await first;
    expect(service.deleted, [1]);
    expect(store.isBusy(ProfileBusyKeys.social(1)), isFalse);
    expect(store.isSaving, isFalse);
  });

  test('keyed deletes do not raise the page-wide saving flag', () async {
    final service = _FakeService();
    final store = ProfileStore(service);
    final run = store.deleteSocialLink(2);
    expect(store.isSaving, isFalse);
    expect(store.isBusy(ProfileBusyKeys.social(2)), isTrue);
    service.pending.complete();
    await run;
    expect(store.isBusy(ProfileBusyKeys.social(2)), isFalse);
  });
}
