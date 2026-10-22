import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/store/professional/tour_store.dart';

import 'support/memory_flag_storage.dart';

void main() {
  late MemoryFlagStorage flags;
  late TourStore store;
  final accountA = tourAccountId(
    email: 'a@example.com',
    role: UserRole.professional,
  );
  final accountB = tourAccountId(
    email: 'b@example.com',
    role: UserRole.professional,
  );

  setUp(() {
    flags = MemoryFlagStorage();
    store = TourStore(flags);
  });

  test('starts with no tour pending', () {
    expect(store.showHome, isFalse);
    expect(store.showProfile, isFalse);
    expect(store.showPool, isFalse);
  });

  test(
    'account id depends on e-mail (any case) and role, hides the e-mail',
    () {
      expect(
        accountA,
        tourAccountId(email: ' A@Example.com ', role: UserRole.professional),
      );
      expect(accountA, isNot(accountB));
      expect(
        accountA,
        isNot(tourAccountId(email: 'a@example.com', role: UserRole.employer)),
      );
      expect(accountA, isNot(contains('example')));
      expect(tourAccountId(email: '', role: UserRole.professional), isNull);
    },
  );

  test(
    'a professional first visit raises home and profile and saves them',
    () async {
      await store.bindAccount(accountA);
      await store.markFirstVisit();
      expect(store.showHome, isTrue);
      expect(store.showProfile, isTrue);
      expect(store.showPool, isFalse);
      expect(flags.values.length, 2);
      expect(
        flags.values.keys.every((k) => k.startsWith('tour.$accountA.')),
        isTrue,
      );
    },
  );

  test('an employer first visit raises home and pool', () async {
    await store.bindAccount(accountA);
    await store.markEmployerFirstVisit();
    expect(store.showHome, isTrue);
    expect(store.showPool, isTrue);
    expect(store.showProfile, isFalse);
  });

  test(
    'finishing clears only that flag and it never comes back by itself',
    () async {
      await store.bindAccount(accountA);
      await store.markFirstVisit();
      await store.clearHome();
      expect(store.showHome, isFalse);
      expect(store.showProfile, isTrue);
      await store.markFirstVisit();
      expect(store.showHome, isFalse);
    },
  );

  test('a cleared tour stays cleared after a restart', () async {
    await store.bindAccount(accountA);
    await store.markFirstVisit();
    await store.clearProfile();
    final restarted = TourStore(flags);
    await restarted.bindAccount(accountA);
    expect(restarted.showHome, isTrue);
    expect(restarted.showProfile, isFalse);
    await restarted.markFirstVisit();
    expect(restarted.showProfile, isFalse);
  });

  test('a different account on the same device still sees its tour', () async {
    await store.bindAccount(accountA);
    await store.markFirstVisit();
    await store.clearHome();
    await store.clearProfile();

    final other = TourStore(flags);
    await other.bindAccount(accountB);
    await other.markFirstVisit();
    expect(other.showHome, isTrue);
    expect(other.showProfile, isTrue);

    await store.bindAccount(accountB);
    expect(store.showHome, isTrue);
    await store.bindAccount(accountA);
    expect(store.showHome, isFalse);
  });

  test('the same e-mail as employer has its own flags', () async {
    final employer = tourAccountId(
      email: 'a@example.com',
      role: UserRole.employer,
    );
    await store.bindAccount(accountA);
    await store.markFirstVisit();
    await store.clearHome();
    await store.bindAccount(employer);
    await store.markEmployerFirstVisit();
    expect(store.showHome, isTrue);
  });

  test(
    'flags raised before the account is known are saved once it is',
    () async {
      await store.markFirstVisit();
      expect(store.showHome, isTrue);
      expect(flags.values, isEmpty);
      await store.bindAccount(accountA);
      expect(store.showHome, isTrue);
      expect(flags.values.length, 2);
    },
  );

  test(
    'a finished tour is not revived by flags raised before binding',
    () async {
      await store.bindAccount(accountA);
      await store.markFirstVisit();
      await store.clearHome();
      final restarted = TourStore(flags);
      await restarted.markFirstVisit();
      await restarted.bindAccount(accountA);
      expect(restarted.showHome, isFalse);
      expect(restarted.showProfile, isTrue);
    },
  );

  test('reset forgets memory but keeps what is saved', () async {
    await store.bindAccount(accountA);
    await store.markFirstVisit();
    store.reset();
    expect(store.showHome, isFalse);
    expect(flags.values.length, 2);
  });

  test('whenReady completes once the account is bound', () async {
    var done = false;
    final waiting = store.whenReady().then((_) => done = true);
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);
    await store.bindAccount(accountA);
    await waiting;
    expect(done, isTrue);
  });

  test('notifies listeners when a flag changes', () async {
    await store.bindAccount(accountA);
    var calls = 0;
    store.addListener(() => calls++);
    await store.markFirstVisit();
    await store.clearHome();
    expect(calls, 2);
  });
}
