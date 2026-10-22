import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/config/cdn_url.dart';
import 'package:second_careers/models/professional/job.dart';

const String _cdn = 'https://cdn.example.com/';

void main() {
  test('relative path is joined to the CDN, with or without slashes', () {
    expect(resolveCdnUrl('employer/logo/a.png', base: _cdn), 'https://cdn.example.com/employer/logo/a.png');
    expect(resolveCdnUrl('/employer/logo/a.png', base: _cdn), 'https://cdn.example.com/employer/logo/a.png');
    expect(resolveCdnUrl('a.png', base: 'https://cdn.example.com'), 'https://cdn.example.com/a.png');
  });

  test('absolute and protocol-relative addresses are kept; http is upgraded', () {
    expect(resolveCdnUrl('https://x.test/a.png', base: _cdn), 'https://x.test/a.png');
    expect(resolveCdnUrl('http://x.test/a.png', base: _cdn), 'https://x.test/a.png');
    expect(resolveCdnUrl('//x.test/a.png', base: _cdn), 'https://x.test/a.png');
  });

  test('empty, nan, folder and no-CDN values give null', () {
    expect(resolveCdnUrl(null, base: _cdn), isNull);
    expect(resolveCdnUrl('  ', base: _cdn), isNull);
    expect(resolveCdnUrl('nan', base: _cdn), isNull);
    expect(resolveCdnUrl('employer/logo/', base: _cdn), isNull);
    expect(resolveCdnUrl('a.png', base: ''), isNull);
  });

  test('Job reads profile_image and keeps it through copyWith', () {
    final job = Job.fromJson({'id': 1, 'profile_image': 'employer/logo/a.png'});
    expect(job.profileImage, 'employer/logo/a.png');
    expect(job.copyWith(savedStatus: 'saved').profileImage, 'employer/logo/a.png');
    expect(Job.fromJson({'id': 2}).profileImage, '');
  });
}
