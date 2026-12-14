import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A captured image saved encrypted on disk.
@immutable
class StoredImage {
  const StoredImage({
    required this.path,
    required this.fileName,
    required this.isPdf,
  });

  final String path;
  final String fileName;
  final bool isPdf;
}

abstract interface class SecureImageStore {
  Future<StoredImage> save(
    Uint8List bytes, {
    required String fileName,
    bool isPdf = false,
  });

  /// Decrypts into memory only. Nothing decrypted is written to disk.
  Future<Uint8List> read(StoredImage image);

  Future<void> delete(StoredImage image);

  /// Removes every capture, e.g. after submitting or abandoning the flow.
  Future<void> deleteAll();
}

/// AES-256-GCM. The key is created once and kept in secure storage
/// (Keychain / Android Keystore), never next to the files.
class AesGcmImageStore implements SecureImageStore {
  AesGcmImageStore({required this.storage, required this.directory});

  final FlutterSecureStorage storage;
  final Directory directory;

  static const _keyName = 'identity_image_key';
  final _algorithm = AesGcm.with256bits();
  SecretKey? _key;

  Future<SecretKey> _secretKey() async {
    if (_key != null) return _key!;
    final saved = await storage.read(key: _keyName);
    if (saved != null) {
      return _key = SecretKey(base64Decode(saved));
    }
    final key = await _algorithm.newSecretKey();
    await storage.write(
      key: _keyName,
      value: base64Encode(await key.extractBytes()),
    );
    return _key = key;
  }

  @override
  Future<StoredImage> save(
    Uint8List bytes, {
    required String fileName,
    bool isPdf = false,
  }) async {
    // A fresh random nonce is generated for every encryption.
    final box = await _algorithm.encrypt(bytes, secretKey: await _secretKey());
    await directory.create(recursive: true);
    final name =
        '${DateTime.now().microsecondsSinceEpoch}'
        '_${Random.secure().nextInt(1 << 32)}.enc';
    final file = File('${directory.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(box.concatenation(), flush: true);
    return StoredImage(path: file.path, fileName: fileName, isPdf: isPdf);
  }

  @override
  Future<Uint8List> read(StoredImage image) async {
    final box = SecretBox.fromConcatenation(
      await File(image.path).readAsBytes(),
      nonceLength: _algorithm.nonceLength,
      macLength: _algorithm.macAlgorithm.macLength,
    );
    final clear = await _algorithm.decrypt(box, secretKey: await _secretKey());
    return Uint8List.fromList(clear);
  }

  @override
  Future<void> delete(StoredImage image) async {
    final file = File(image.path);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteAll() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  }
}
