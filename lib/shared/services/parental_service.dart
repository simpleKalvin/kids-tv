import 'package:get_storage/get_storage.dart';

/// 家长区 PIN 校验服务。
///
/// 本期明文存储 4 位 PIN（沿用初始架构 spec，后续可升级 hash）。
/// 无存储记录时返回默认 PIN `0000`。
class ParentalService {
  /// 构造。box 为已初始化的 GetStorage 容器。
  ParentalService(this.box);

  final GetStorage box;

  static const String _pinKey = 'parental_pin';
  static const String _defaultPin = '0000';

  /// 校验 [pin] 是否正确。
  bool verify(String pin) => pin == getPin();

  /// 读取当前 PIN；无记录返回默认 `0000`。
  String getPin() => box.read<String>(_pinKey) ?? _defaultPin;

  /// 设置新 PIN（明文存储）。
  Future<void> setPin(String pin) async => box.write(_pinKey, pin);
}
