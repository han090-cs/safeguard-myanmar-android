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

  static Future<void> openUrl(String url) async {
    await _channel.invokeMethod<bool>('openUrl', {'url': url});
  }

  static Future<void> dialPhone(String number) async {
    await _channel.invokeMethod<bool>('dialPhone', {'number': number});
  }

  static Future<void> shareText(String text, {String subject = 'SafeGuard Myanmar'}) async {
    await _channel.invokeMethod<bool>('shareText', {
      'text': text,
      'subject': subject,
    });
  }
}
