import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

/// A wrapper class of persistent storage service
class LocalStorage {
  final _logger = GetIt.instance.get<Logger>();
  final _storage = const FlutterSecureStorage();
  AndroidOptions? aoptions = const AndroidOptions(
    encryptedSharedPreferences: true,
    sharedPreferencesName: 'deal',
  );
  IOSOptions? ioptions = const IOSOptions();

  /// If options is not specified, dafault value will be used.
  ///
  /// - [aoptions] details: see `AndroidOptions` class documentation
  /// - [ioptions] details: https://developer.apple.com/documentation/security/keychain_services/keychain_items/item_attribute_keys_and_values?language=objc
  LocalStorage({this.aoptions, this.ioptions});

  Future<void> write({required String key, required String value}) async {
    _logger.d('Local storage write - $key: $value');
    await _storage.write(
        key: key, value: value, aOptions: aoptions, iOptions: ioptions);
  }

  Future<String?> read({required String key}) async {
    return _storage.read(key: key, aOptions: aoptions, iOptions: ioptions);
  }

  Future<void> delete({required String key}) async {
    _logger.d('Local storage delete: $key');
    await _storage.delete(key: key, aOptions: aoptions, iOptions: ioptions);
  }
}
