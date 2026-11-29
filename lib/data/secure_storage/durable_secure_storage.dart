import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:waterfly_secure_storage/waterfly_secure_storage.dart';

class DurableSecureStorage {
  const DurableSecureStorage({
    FlutterSecureStorage secureStorage = const FlutterSecureStorage(),
  }) : _secureStorage = secureStorage;

  static const AndroidOptions _androidOptions = AndroidOptions(
    resetOnError: false,
    migrateOnAlgorithmChange: false,
  );
  final FlutterSecureStorage _secureStorage;

  Future<String?> read({required String key}) =>
      _run(() => _secureStorage.read(key: key, aOptions: _androidOptions));

  Future<void> write({required String key, required String value}) => _run(
    () =>
        _secureStorage.write(key: key, value: value, aOptions: _androidOptions),
  );

  Future<void> delete({required String key}) =>
      _run(() => _secureStorage.delete(key: key, aOptions: _androidOptions));

  Future<T> _run<T>(Future<T> Function() operation) =>
      withSecureStorageLock(SecureStorageLock.operations, () async {
        final T result = await operation();
        await persistSecureStorage();
        return result;
      });
}
