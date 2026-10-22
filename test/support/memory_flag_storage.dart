import 'package:second_careers/utils/flag_storage.dart';

/// In-memory stand-in for the secure-storage backed [FlagStorage].
class MemoryFlagStorage implements FlagStorage {
  final Map<String, bool> values = {};

  @override
  Future<bool> read(String key) async => values[key] ?? false;

  @override
  Future<void> write(String key, {required bool value}) async {
    if (value) {
      values[key] = true;
    } else {
      values.remove(key);
    }
  }
}
