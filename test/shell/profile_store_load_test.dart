import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/professional/profile_service.dart';
import 'package:second_careers/store/professional/profile_store.dart';

import '../support/memory_token_storage.dart';

class _BrokenService extends ProfileService {
  _BrokenService() : super(ApiClient(tokens: MemoryTokenStorage()));

  @override
  Future<Never> fetchProfile() async => throw StateError('unexpected payload');
}

void main() {
  test('an unexpected failure ends in the retry state, not a stuck skeleton', () async {
    final store = ProfileStore(_BrokenService());
    await store.refresh();
    expect(store.error, isNotNull);
    expect(store.profile, isNull);
    expect(store.isLoading, isFalse);
  });
}
