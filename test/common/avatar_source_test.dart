import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/config/cdn_url.dart';
import 'package:second_careers/models/common/avatar_source.dart';
import 'package:second_careers/models/common/picked_document.dart';
import 'package:second_careers/models/employer/employer_org_profile.dart';
import 'package:second_careers/models/common/user_summary.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';

import '../support/memory_token_storage.dart';

const _cdn = 'https://cdn.test/';
const _default = 'professional/profile-pic/default_profile_picture.png';

class _FakeUserService implements UserService {
  String image = 'professional/profile-pic/a.png';
  int fetches = 0;

  @override
  Future<UserSummary> fetchSummary() async {
    fetches++;
    return UserSummary.fromJson({
      'user_details': [
        {'first_name': 'Asha', 'last_name': 'Rao', 'profile_image': image},
      ],
    });
  }
}

ApiClient _api(List<String> paths) => ApiClient(
  tokens: MemoryTokenStorage(),
  client: MockClient((request) async {
    paths.add(request.url.path);
    return http.Response(
      jsonEncode({
        'error_code': 0,
        'message': 'ok',
        'data': {'company_name': 'Acme'},
      }),
      200,
    );
  }),
);

void main() {
  test('resolve: empty or nan gives the web default, photos pass through', () {
    expect(AvatarSource.resolve(''), _default);
    expect(AvatarSource.resolve(null), _default);
    expect(AvatarSource.resolve('nan'), _default);
    expect(
      AvatarSource.resolve(
        'employer/logo/default_profile_picture.png',
        version: 2,
      ),
      'employer/logo/default_profile_picture.png',
    );
    expect(AvatarSource.resolve('p/a.png', version: 2), 'p/a.png?v=2');
    expect(AvatarSource.resolve('p/a.png?x=1', version: 2), 'p/a.png?x=1&v=2');
    expect(
      resolveCdnUrl(AvatarSource.resolve(''), base: _cdn),
      'https://cdn.test/$_default',
    );
  });

  test(
    'after a photo change the user store refetches and the URL changes',
    () async {
      final service = _FakeUserService();
      final store = UserStore(service);
      await store.load();
      final before = store.photoPath;
      service.image = 'professional/profile-pic/a.png';
      await store.refresh(bustPhoto: true);
      expect(service.fetches, 2);
      expect(store.photoPath, isNot(before));
      service.image = '';
      await store.refresh(bustPhoto: true);
      expect(store.photoPath, _default);
    },
  );

  test(
    'top bar and drawer read the same source; employer falls back to the logo',
    () async {
      final store = UserStore(_FakeUserService()..image = '');
      await store.load();
      expect(store.avatarPath(), store.photoPath);
      final org = EmployerOrgProfile.fromJson(const {
        'company_name': 'Acme',
        'profile_image': 'employer/logo/acme.png',
      });
      expect(
        store.avatarPath(fallback: org.hasLogo ? org.logo : ''),
        'employer/logo/acme.png',
      );
      final withPhoto = UserStore(_FakeUserService());
      await withPhoto.load();
      expect(
        withPhoto.avatarPath(fallback: 'employer/logo/acme.png'),
        'professional/profile-pic/a.png',
      );
    },
  );

  test(
    'employer logo upload and delete notify so the user details refresh',
    () async {
      final paths = <String>[];
      var changed = 0;
      final store = EmployerProfileStore(
        EmployerProfileService(_api(paths)),
        onPhotoChanged: () => changed++,
      );
      final file = PickedDocument(
        name: 'a.png',
        size: 3,
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(await store.uploadLogo(file), isNull);
      expect(await store.deleteLogo(), isNull);
      expect(changed, 2);
      expect(paths, contains('/upload_user_profile_pic'));
      expect(paths, contains('/delete_user_profile_pic'));
    },
  );
}
