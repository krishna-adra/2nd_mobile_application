import 'package:http/http.dart' as http;

import '../../models/common/picked_document.dart';
import 'api_exception.dart';

/// Turns a picked file into a multipart part named [field], from its path on
/// mobile or its bytes on web.
Future<http.MultipartFile> multipartFromPicked(
  String field,
  PickedDocument file,
) async {
  final path = file.path;
  final bytes = file.bytes;
  if (path != null) {
    return http.MultipartFile.fromPath(field, path, filename: file.name);
  }
  if (bytes != null) {
    return http.MultipartFile.fromBytes(field, bytes, filename: file.name);
  }
  throw const ApiException('Could not read the selected file.');
}
