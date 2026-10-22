import 'cdn_url.dart';

/// CDN file names of the Home "Founders' message" video and its poster; the
/// web builds the same addresses from `NEXT_PUBLIC_URL_SECOND_CAREERS_CDN`.
const String kFoundersVideoPath = 'home_2nd_careers.mp4';
const String kFoundersPosterPath = '2nd-thumbnails.png';

/// Address of the founders' video (a direct mp4), or '' when no CDN is set.
String foundersVideoUrl({String? base}) =>
    resolveCdnUrl(kFoundersVideoPath, base: base) ?? '';
