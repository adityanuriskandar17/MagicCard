import 'package:flutter/services.dart';

class HceService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.nfc_hce_demo/hce',
  );

  /// Set card data untuk HCE emulation
  static Future<bool> setCardData(List<int> data) async {
    try {
      final result = await _channel.invokeMethod<bool>('setCardData', {
        'data': Uint8List.fromList(data),
      });
      return result ?? false;
    } catch (e) {
      print('Error setting card data: $e');
      return false;
    }
  }

  /// Get card data yang tersimpan
  static Future<List<int>?> getCardData() async {
    try {
      final result = await _channel.invokeMethod<Uint8List>('getCardData');
      return result?.toList();
    } catch (e) {
      print('Error getting card data: $e');
      return null;
    }
  }

  /// Clear card data
  static Future<bool> clearCardData() async {
    try {
      final result = await _channel.invokeMethod<bool>('clearCardData');
      return result ?? false;
    } catch (e) {
      print('Error clearing card data: $e');
      return false;
    }
  }

  /// Check if NFC is enabled
  static Future<bool> isNfcEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isNfcEnabled');
      return result ?? false;
    } catch (e) {
      print('Error checking NFC status: $e');
      return false;
    }
  }
}
