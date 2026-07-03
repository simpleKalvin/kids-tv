import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:get_storage/get_storage.dart';

/// 家长区 PIN 校验服务（SHA-256 + salt）。
///
/// 对外只暴露 verify/setPin/changePin。存储为 sha256(salt+pin) 的 hex。
/// 兼容旧版明文 PIN：首次 verify 时检测明文（4 位数字）自动 hash 迁移。
class ParentalService {
  /// 构造。box 为已初始化的 GetStorage 容器。
  ParentalService(this.box);

  final GetStorage box;

  static const String _pinKey = 'parental_pin';
  static const String _saltKey = 'parental_salt';
  static const String _defaultPin = '0000';

  /// 校验 [pin]。
  ///
  /// 若存储的是旧版明文（4 位数字），先迁移为 hash 再校验。
  bool verify(String pin) {
    final stored = _readStored();
    if (stored == null) return pin == _defaultPin; // 无记录用默认
    if (_isPlaintext(stored)) {
      // 旧明文：比对，命中则迁移
      if (stored == pin) {
        _migrateToHash(pin);
        return true;
      }
      return false;
    }
    return stored == _hash(pin);
  }

  /// 设置新 PIN（hash 存储）。
  Future<void> setPin(String pin) async {
    await box.write(_pinKey, _hash(pin));
  }

  /// 改 PIN：验证旧 PIN 正确后设新。返回是否成功。
  Future<bool> changePin(String oldPin, String newPin) async {
    if (!verify(oldPin)) return false;
    await setPin(newPin);
    return true;
  }

  // —— 内部 ——

  String? _readStored() => box.read<String>(_pinKey);

  /// 检测是否旧版明文（恰好 4 位数字）。
  bool _isPlaintext(String s) => s.length == 4 && int.tryParse(s) != null;

  /// 明文迁移为 hash。
  Future<void> _migrateToHash(String plaintext) async {
    await box.write(_pinKey, _hash(plaintext));
  }

  /// sha256(salt + pin) hex。salt 懒初始化并持久化。
  String _hash(String pin) {
    var salt = box.read<String>(_saltKey);
    if (salt == null) {
      salt = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
      box.write(_saltKey, salt);
    }
    final bytes = utf8.encode('$salt$pin');
    return sha256.convert(bytes).toString();
  }
}
