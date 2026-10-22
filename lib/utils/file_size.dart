const int _kBytesPerKilobyte = 1024;
const int _kBytesPerMegabyte = _kBytesPerKilobyte * 1024;

/// "128 KB" or "1.4 MB" for a file of [bytes]; under 1 KB shows "1 KB".
String formatFileSize(int bytes) {
  if (bytes >= _kBytesPerMegabyte) {
    return '${(bytes / _kBytesPerMegabyte).toStringAsFixed(1)} MB';
  }
  final kilobytes = (bytes / _kBytesPerKilobyte).round();
  return '${kilobytes < 1 ? 1 : kilobytes} KB';
}
