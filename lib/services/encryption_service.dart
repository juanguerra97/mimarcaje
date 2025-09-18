import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class EncryptionService {
  final storage = FlutterSecureStorage();
  final encrypt.Key key = encrypt.Key.fromUtf8(
    '+9TQ3WpyRVSczjb7G/Cy+mLoIzuyaQBP',
  );
  encrypt.IV? iv;
  late encrypt.Encrypter encrypter = encrypt.Encrypter(encrypt.AES(key));

  EncryptionService() {}

  Future<encrypt.IV> _getIv() async {
    final _iv = await storage.read(key: 'encrypt.iv');
    encrypt.IV iv;
    if (_iv == null) {
      iv = encrypt.IV.fromLength(16);
      await storage.write(key: 'encrypt.iv', value: iv.base64);
    } else {
      iv = encrypt.IV.fromBase64(_iv);
    }
    return iv;
  }

  Future<String> encryptValue(String value) async {
    iv ??= await _getIv();
    return encrypter.encrypt(value, iv: iv).base64;
  }

  Future<String> decryptValue(String value) async {
    iv ??= await _getIv();
    return encrypter.decrypt64(value, iv: iv);
  }
}
