import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_models.dart';

class SafeGuardApiService {
  static const String baseUrl = 'https://safeguard-myanmar.vercel.app';
  static const String currentVersion = '2.0.2';
  static const String githubRepo = 'han090-cs/safeguard-myanmar-android';

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'User-Agent': 'SafeGuardMyanmarFlutter/2.0.2 (Android)',
  };

  String _weatherCacheKey(double lat, double lon) =>
      'sg_weather_v2_${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';

  Future<WeatherBundle?> loadCachedWeather(double lat, double lon) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_weatherCacheKey(lat, lon));
      if (raw == null || raw.isEmpty) return null;
      return WeatherBundle.fromApiJson(
        jsonDecode(raw) as Map<String, dynamic>,
        fromCache: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<WeatherBundle> fetchWeather(double lat, double lon) async {
    try {
      final uri = Uri.parse('$baseUrl/api/weather').replace(queryParameters: {
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
      });
      final resp = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        final rawText = utf8.decode(resp.bodyBytes);
        final json = jsonDecode(rawText) as Map<String, dynamic>;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_weatherCacheKey(lat, lon), rawText);
        return WeatherBundle.fromApiJson(json, fromCache: false);
      }
    } catch (_) {
      // Fall through to direct Open-Meteo resilience path
    }

    // Direct Open-Meteo fallback so weather works even if Vercel cold-starts or times out
    try {
      final omUri = Uri.parse('https://api.open-meteo.com/v1/forecast').replace(
        queryParameters: {
          'latitude': lat.toStringAsFixed(4),
          'longitude': lon.toStringAsFixed(4),
          'current':
              'temperature_2m,relative_humidity_2m,apparent_temperature,pressure_msl,visibility,wind_speed_10m,is_day,weather_code',
          'hourly':
              'temperature_2m,precipitation_probability,precipitation,weather_code',
          'daily':
              'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_sum,precipitation_probability_max,uv_index_max,wind_gusts_10m_max',
          'timezone': 'auto',
          'forecast_days': '7',
        },
      );
      final resp = await http
          .get(omUri, headers: _headers)
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        final om = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
        final wrapped = {
          'weather': om,
          'air_quality': {},
          'meta': {
            'provider': 'Open-Meteo Direct',
            'fetched_at': DateTime.now().millisecondsSinceEpoch / 1000.0,
          },
        };
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_weatherCacheKey(lat, lon), jsonEncode(wrapped));
        return WeatherBundle.fromApiJson(wrapped, fromCache: false);
      }
    } catch (_) {}

    final cached = await loadCachedWeather(lat, lon);
    if (cached != null) return cached;
    throw Exception('ရာသီဥတု ဒေတာ ရယူ၍မရပါ။ အင်တာနက်စစ်ဆေးပြီး ပြန်စမ်းပါ။');
  }

  Future<AlertsBundle> fetchAlerts(double lat, double lon, String region) async {
    final dmhAlerts = <DmhAlert>[];
    final forecastAlerts = <ForecastAlert>[];
    final nearbyHazards = <HazardItem>[];
    RiverTrend? river;
    var dmhStatusText = '';
    var dmhStale = false;

    final latS = lat.toStringAsFixed(4);
    final lonS = lon.toStringAsFixed(4);

    final results = await Future.wait([
      _safeGetJson(
        Uri.parse('$baseUrl/api/dmh/alerts').replace(queryParameters: {
          'lat': latS,
          'lon': lonS,
          if (region.isNotEmpty) 'region': region,
        }),
      ),
      _safeGetJson(
        Uri.parse('$baseUrl/api/forecast-alerts').replace(queryParameters: {
          'lat': latS,
          'lon': lonS,
        }),
      ),
      _safeGetJson(
        Uri.parse('$baseUrl/api/hazard-feed').replace(queryParameters: {
          'lat': latS,
          'lon': lonS,
        }),
        timeout: const Duration(seconds: 25),
      ),
    ]);

    final dmhJson = results[0];
    if (dmhJson != null) {
      final list = (dmhJson['alerts'] as List?) ?? [];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          dmhAlerts.add(DmhAlert.fromJson(item));
        }
      }
      final st = dmhJson['source_status'];
      if (st is Map<String, dynamic>) {
        dmhStale = st['stale'] == true || st['ok'] == false;
        // Top announcements live under source_status.watch; without these the
        // app wrongly says "no DMH warnings" while an announcement is active.
        final watch = (st['watch'] as List?) ?? [];
        for (final w in watch) {
          if (w is Map<String, dynamic>) {
            final title = (w['title'] ?? w['title_en'] ?? '').toString().trim();
            if (title.isEmpty) continue;
            if (dmhAlerts.any((a) => a.id == (w['nid'] ?? '').toString())) continue;
            dmhAlerts.add(DmhAlert(
              id: (w['nid'] ?? '').toString(),
              type: (w['kind'] ?? 'announcement').toString(),
              active: false,
              titleMy: title,
              titleEn: (w['title_en'] ?? title).toString(),
              summaryMy: '',
              summaryEn: '',
              url: (w['url_my'] ?? w['url_en'] ?? 'https://www.moezala.gov.mm/').toString(),
              regions: const [],
            ));
          }
        }
        final checked = (st['last_success_at'] ?? st['last_checked'] ?? st['updated_at'] ?? dmhJson['updated_at'] ?? '').toString();
        if (checked.isNotEmpty) {
          dmhStatusText = checked.length > 16 ? checked.substring(0, 16).replaceAll('T', ' ') : checked;
        }
      }
    }

    final faJson = results[1];
    if (faJson != null) {
      final list = (faJson['forecast'] as List?) ?? [];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          forecastAlerts.add(ForecastAlert.fromJson(item));
        }
      }
    }

    final hzJson = results[2];
    if (hzJson != null) {
      final list = (hzJson['alerts'] as List?) ?? [];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          nearbyHazards.add(HazardItem.fromJson(item));
        }
      }
      final rv = hzJson['river'];
      if (rv is Map<String, dynamic>) {
        river = RiverTrend.fromJson(rv);
      }
    }

    return AlertsBundle(
      dmhAlerts: dmhAlerts,
      forecastAlerts: forecastAlerts,
      nearbyHazards: nearbyHazards,
      riverTrend: river,
      dmhStatusText: dmhStatusText,
      dmhStale: dmhStale,
    );
  }

  Future<List<PlaceLocation>> searchMyanmarPlaces(String query) async {
    final q = query.trim();
    if (q.isEmpty) return PlaceLocation.presetCities;

    final json = await _safeGetJson(
      Uri.parse('$baseUrl/api/mimu-search').replace(queryParameters: {
        'q': q,
        'limit': '12',
      }),
    );
    if (json != null) {
      final list = (json['results'] as List?) ?? [];
      final out = list
          .whereType<Map<String, dynamic>>()
          .map(PlaceLocation.fromJson)
          .where((p) => p.name.isNotEmpty)
          .toList();
      if (out.isNotEmpty) return out;
    }

    // Local preset filter fallback when offline
    final lower = q.toLowerCase();
    return PlaceLocation.presetCities
        .where((p) =>
            p.name.toLowerCase().contains(lower) ||
            p.region.toLowerCase().contains(lower) ||
            p.regionMy.toLowerCase().contains(lower))
        .toList();
  }

  Future<List<HospitalItem>> fetchNearestHospitals(double lat, double lon) async {
    final json = await _safeGetJson(
      Uri.parse('$baseUrl/api/hospitals/nearest').replace(queryParameters: {
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
        'limit': '12',
      }),
    );
    if (json == null) return [];
    try {
      final list = (json['results'] as List?) ?? [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(HospitalItem.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<AgriBundle?> fetchAgri(double lat, double lon) async {
    final json = await _safeGetJson(
      Uri.parse('$baseUrl/api/agri').replace(queryParameters: {
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
      }),
    );
    if (json == null) return null;
    try {
    final locZone = (json['location_zone'] as Map<String, dynamic>?) ?? {};
    final zoneId = locZone['zone']?.toString();
    final zonesMap = (json['zones'] as Map<String, dynamic>?) ?? {};
    final zoneObj =
        (zoneId != null ? zonesMap[zoneId] : null) as Map<String, dynamic>?;

    final cropsRaw = (json['crops'] as List?) ?? [];
    final allCrops = cropsRaw
        .whereType<Map<String, dynamic>>()
        .map(CropItem.fromJson)
        .toList();

    final filtered = zoneId == null
        ? allCrops
        : allCrops.where((c) => c.zones.isEmpty || c.zones.contains(zoneId)).toList();

    return AgriBundle(
      zoneId: zoneId,
      zoneNameMy: (zoneObj?['my'] ?? locZone['my'] ?? 'မြန်မာနိုင်ငံ စိုက်ပျိုးဇုန်').toString(),
      zoneNameEn: (zoneObj?['en'] ?? locZone['en'] ?? 'Myanmar Agro-Zone').toString(),
      crops: filtered.isNotEmpty ? filtered : allCrops,
    );
    } catch (_) {
      return null;
    }
  }

  Future<AppUpdateInfo?> checkForUpdate() async {
    try {
      final uri = Uri.parse('https://api.github.com/repos/$githubRepo/releases/latest');
      final resp = await http.get(
        uri,
        headers: {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'SafeGuardMyanmarFlutter/$currentVersion',
        },
      ).timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return null;

      final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] ?? '').toString().trim();
      final latest = rawTag.replaceFirst(RegExp(r'^[vV]'), '');
      if (latest.isEmpty || !_isNewer(latest, currentVersion)) return null;

      var dlUrl = (data['html_url'] ?? 'https://github.com/$githubRepo/releases/latest').toString();
      final assets = (data['assets'] as List?) ?? [];
      for (final a in assets) {
        if (a is Map<String, dynamic>) {
          final name = (a['name'] ?? '').toString().toLowerCase();
          final u = (a['browser_download_url'] ?? '').toString();
          if (name.endsWith('.apk') && u.startsWith('http')) {
            dlUrl = u;
            break;
          }
        }
      }

      return AppUpdateInfo(
        latestVersion: latest,
        downloadUrl: dlUrl,
        notes: (data['body'] ?? 'Version $latest is ready.').toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static bool _isNewer(String latest, String current) {
    final l = latest
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final c = current
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final n = l.length > c.length ? l.length : c.length;
    for (var i = 0; i < n; i++) {
      final lv = i < l.length ? l[i] : 0;
      final cv = i < c.length ? c[i] : 0;
      if (lv > cv) return true;
      if (lv < cv) return false;
    }
    return false;
  }

  Future<Map<String, dynamic>?> _safeGetJson(
    Uri uri, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final resp = await http.get(uri, headers: _headers).timeout(timeout);
      if (resp.statusCode == 200) {
        return jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }
}
