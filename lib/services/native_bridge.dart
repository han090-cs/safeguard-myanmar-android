import 'package:flutter/services.dart';

class NativeBridge {
  static const _channel = MethodChannel('com.safeguard.myanmar/native');

  static Future<Map<String, double>?> getCurrentLocation() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('getCurrentLocation');
      if (res == null) return null;
      final lat = (res['lat'] as num?)?.toDouble();
      final lon = (res['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) return null;
      return {'lat': lat, 'lon': lon};
    } catch (_) {
      return null;
    }
  }

  static Future<bool> openUrl(String url) async {
    try {
      return await _channel.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> dialPhone(String number) async {
    try {
      return await _channel.invokeMethod<bool>('dialPhone', {'number': number}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> shareText(String text, {String subject = 'SafeGuard Myanmar'}) async {
    try {
      return await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'subject': subject,
      }) ?? false;
    } catch (_) {
      return false;
    }
  }
}
