import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/config/cdn_url.dart';
import 'package:second_careers/models/common/avatar_source.dart';
import 'package:second_careers/models/common/user_summary.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';

const _cdn = 'https://cdn.test/';

class _FakeUserService implements UserService {
  _FakeUserService(this.image);

  final String image;

  @override
  Future<UserSummary> fetchSummary() async => UserSummary.fromJson({
    'notification_count': 1,
    'user_details': [
      {'first_name': 'Priya', 'last_name': 'Nair', 'profile_image': image},
    ],
  });
}

void main() {
  test('professional photo resolves against the CDN, the default picture shows the default image', () async {
    final store = UserStore(_FakeUserService('professional/profile-pic/p.png'));
    await store.load();
    expect(
      resolveCdnUrl(store.photoPath, base: _cdn),
      'https://cdn.test/professional/profile-pic/p.png',
    );
    final none = UserStore(
      _FakeUserService('professional/profile-pic/default_profile_picture.png'),
    );
    await none.load();
    expect(
      none.photoPath,
      'professional/profile-pic/default_profile_picture.png',
    );
    expect(
      resolveCdnUrl(none.photoPath, base: _cdn),
      'https://cdn.test/professional/profile-pic/default_profile_picture.png',
    );
  });

  test(
    'a profile refresh with bustPhoto adds a cache-busting version',
    () async {
      final store = UserStore(
        _FakeUserService('professional/profile-pic/p.png'),
      );
      await store.load();
      await store.refresh(bustPhoto: true);
      expect(store.photoPath, 'professional/profile-pic/p.png?v=1');
      expect(
        resolveCdnUrl(store.photoPath, base: _cdn),
        'https://cdn.test/professional/profile-pic/p.png?v=1',
      );
      store.clear();
      expect(store.photoPath, AvatarSource.defaultPath);
    },
  );
}
