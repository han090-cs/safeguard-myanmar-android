class PlaceLocation {
  final String name;
  final String region;
  final String regionMy;
  final double lat;
  final double lon;
  final String type;

  const PlaceLocation({
    required this.name,
    required this.region,
    required this.regionMy,
    required this.lat,
    required this.lon,
    this.type = 'Town',
  });

  String displayName(bool isMy) => name;

  String displayRegion(bool isMy) {
    if (isMy && regionMy.isNotEmpty) return regionMy;
    return region;
  }

  factory PlaceLocation.fromJson(Map<String, dynamic> j) {
    return PlaceLocation(
      name: (j['name'] ?? '').toString().trim(),
      region: (j['region'] ?? '').toString().trim(),
      regionMy: (j['region_my'] ?? j['region'] ?? '').toString().trim(),
      lat: _num(j['latitude']) ?? _num(j['lat']) ?? 21.9588,
      lon: _num(j['longitude']) ?? _num(j['lon']) ?? 96.0891,
      type: (j['type'] ?? 'Town').toString(),
    );
  }

  static double? _num(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

  Map<String, dynamic> toJson() => {
        'name': name,
        'region': region,
        'region_my': regionMy,
        'latitude': lat,
        'longitude': lon,
        'type': type,
      };

  static const PlaceLocation mandalay = PlaceLocation(
    name: 'မန္တလေး',
    region: 'Mandalay',
    regionMy: 'မန္တလေးတိုင်းဒေသကြီး',
    lat: 21.9588,
    lon: 96.0891,
  );

  static const List<PlaceLocation> presetCities = [
    PlaceLocation(
      name: 'မန္တလေး',
      region: 'Mandalay',
      regionMy: 'မန္တလေးတိုင်းဒေသကြီး',
      lat: 21.9588,
      lon: 96.0891,
    ),
    PlaceLocation(
      name: 'ရန်ကုန်',
      region: 'Yangon',
      regionMy: 'ရန်ကုန်တိုင်းဒေသကြီး',
      lat: 16.8409,
      lon: 96.1735,
    ),
    PlaceLocation(
      name: 'နေပြည်တော်',
      region: 'Nay Pyi Taw',
      regionMy: 'နေပြည်တော်',
      lat: 19.7633,
      lon: 96.0785,
    ),
    PlaceLocation(
      name: 'မိုးကုတ်',
      region: 'Mandalay',
      regionMy: 'မန္တလေးတိုင်းဒေသကြီး',
      lat: 22.9228,
      lon: 96.5059,
    ),
    PlaceLocation(
      name: 'တောင်ကြီး',
      region: 'Shan (South)',
      regionMy: 'ရှမ်းပြည်နယ် (တောင်ပိုင်း)',
      lat: 20.7892,
      lon: 97.0378,
    ),
    PlaceLocation(
      name: 'မော်လမြိုင်',
      region: 'Mon',
      regionMy: 'မွန်ပြည်နယ်',
      lat: 16.4905,
      lon: 97.6283,
    ),
    PlaceLocation(
      name: 'ပုသိမ်',
      region: 'Ayeyarwady',
      regionMy: 'ဧရာဝတီတိုင်းဒေသကြီး',
      lat: 16.7792,
      lon: 94.7321,
    ),
    PlaceLocation(
      name: 'မြစ်ကြီးနား',
      region: 'Kachin',
      regionMy: 'ကချင်ပြည်နယ်',
      lat: 25.3833,
      lon: 97.4000,
    ),
    PlaceLocation(
      name: 'စစ်တွေ',
      region: 'Rakhine',
      regionMy: 'ရခိုင်ပြည်နယ်',
      lat: 20.1462,
      lon: 92.8984,
    ),
    PlaceLocation(
      name: 'မကွေး',
      region: 'Magway',
      regionMy: 'မကွေးတိုင်းဒေသကြီး',
      lat: 20.1496,
      lon: 94.9325,
    ),
  ];
}

class WeatherCodeInfo {
  final String en;
  final String my;
  final String emoji;

  const WeatherCodeInfo(this.en, this.my, this.emoji);

  String label(bool isMy) => isMy ? my : en;

  static WeatherCodeInfo fromCode(int code) {
    const map = <int, WeatherCodeInfo>{
      0: WeatherCodeInfo('Clear sky', 'ကောင်းကင်ကြည်လင်နေ', '☀️'),
      1: WeatherCodeInfo('Mainly clear', 'အများအားဖြင့် ကြည်လင်နေ', '🌤️'),
      2: WeatherCodeInfo('Partly cloudy', 'တိမ်အနည်းငယ်ရှိ', '⛅'),
      3: WeatherCodeInfo('Overcast', 'တိမ်ထူထပ်', '☁️'),
      45: WeatherCodeInfo('Fog', 'မြူကျ', '🌫️'),
      48: WeatherCodeInfo('Rime fog', 'မြူထူကျ', '🌫️'),
      51: WeatherCodeInfo('Light drizzle', 'မိုးဖွဲဖွဲရွာ', '🌦️'),
      53: WeatherCodeInfo('Drizzle', 'မိုးဖွဲရွာ', '🌦️'),
      55: WeatherCodeInfo('Heavy drizzle', 'မိုးဖွဲများများရွာ', '🌧️'),
      61: WeatherCodeInfo('Light rain', 'မိုးအနည်းငယ်ရွာ', '🌦️'),
      63: WeatherCodeInfo('Rain', 'မိုးရွာ', '🌧️'),
      65: WeatherCodeInfo('Heavy rain', 'မိုးသည်းထန်စွာရွာ', '🌧️'),
      80: WeatherCodeInfo('Rain showers', 'မိုးတစ်ချက်တစ်ချက်ရွာ', '🌦️'),
      81: WeatherCodeInfo('Moderate showers', 'မိုးတစ်ချက်တစ်ချက် များများရွာ', '🌧️'),
      82: WeatherCodeInfo('Heavy showers', 'မိုးသည်းထန်စွာ တစ်ချက်တစ်ချက်ရွာ', '⛈️'),
      95: WeatherCodeInfo('Thunderstorm', 'မိုးကြိုးမုန်တိုင်း', '⛈️'),
      96: WeatherCodeInfo('Thunderstorm + hail', 'မိုးကြိုးမုန်တိုင်းနဲ့ မိုးသီးကျ', '⛈️'),
      99: WeatherCodeInfo('Severe thunderstorm', 'မိုးကြိုးမုန်တိုင်း ပြင်းထန်', '⛈️'),
    };
    return map[code] ?? const WeatherCodeInfo('Weather', 'ရာသီဥတု', '🌤️');
  }
}

class CurrentWeather {
  final double tempC;
  final double feelsLikeC;
  final int humidity;
  final double windKmh;
  final double pressureHpa;
  final double visibilityKm;
  final int weatherCode;
  final bool isDay;
  final String timeIso;

  const CurrentWeather({
    required this.tempC,
    required this.feelsLikeC,
    required this.humidity,
    required this.windKmh,
    required this.pressureHpa,
    required this.visibilityKm,
    required this.weatherCode,
    required this.isDay,
    required this.timeIso,
  });
}

class HourlyPoint {
  final String timeIso;
  final double tempC;
  final int rainProb;
  final double rainMm;
  final int weatherCode;

  const HourlyPoint({
    required this.timeIso,
    required this.tempC,
    required this.rainProb,
    required this.rainMm,
    required this.weatherCode,
  });
}

class DailyForecast {
  final String date;
  final int weatherCode;
  final double maxC;
  final double minC;
  final double rainMm;
  final int rainProbMax;
  final double windGustMax;
  final double uvMax;
  final String sunrise;
  final String sunset;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxC,
    required this.minC,
    required this.rainMm,
    required this.rainProbMax,
    required this.windGustMax,
    required this.uvMax,
    required this.sunrise,
    required this.sunset,
  });
}

class AirQualityData {
  final int? usAqi;
  final double? pm25;
  final double? pm10;

  const AirQualityData({this.usAqi, this.pm25, this.pm10});
}

class WeatherBundle {
  final CurrentWeather current;
  final List<HourlyPoint> hourly;
  final List<DailyForecast> daily;
  final AirQualityData airQuality;
  final String provider;
  final String modelLabel;
  final bool fromCache;
  final DateTime fetchedAt;

  const WeatherBundle({
    required this.current,
    required this.hourly,
    required this.daily,
    required this.airQuality,
    required this.provider,
    required this.modelLabel,
    required this.fromCache,
    required this.fetchedAt,
  });

  static double _d(dynamic v, [double fallback = 0]) {
    if (v is num && v.isFinite) return v.toDouble();
    return double.tryParse('$v') ?? fallback;
  }

  static int _i(dynamic v, [int fallback = 0]) {
    if (v is num && v.isFinite) return v.round();
    return int.tryParse('$v') ?? fallback;
  }

  factory WeatherBundle.fromApiJson(
    Map<String, dynamic> root, {
    bool fromCache = false,
  }) {
    final w = (root['weather'] as Map<String, dynamic>?) ?? root;
    final curr = (w['current'] as Map<String, dynamic>?) ?? {};
    final hourlyMap = (w['hourly'] as Map<String, dynamic>?) ?? {};
    final dailyMap = (w['daily'] as Map<String, dynamic>?) ?? {};
    final aqRoot = (root['air_quality'] as Map<String, dynamic>?) ?? {};
    final aqCurr = (aqRoot['current'] as Map<String, dynamic>?) ?? {};
    final meta = (root['meta'] as Map<String, dynamic>?) ?? {};

    final visM = _d(curr['visibility'], 10000);
    final current = CurrentWeather(
      tempC: _d(curr['temperature_2m']),
      feelsLikeC: _d(curr['apparent_temperature'], _d(curr['temperature_2m'])),
      humidity: _i(curr['relative_humidity_2m']),
      windKmh: _d(curr['wind_speed_10m']),
      pressureHpa: _d(curr['pressure_msl'], 1013),
      visibilityKm: visM > 200 ? visM / 1000.0 : visM,
      weatherCode: _i(curr['weather_code']),
      isDay: _i(curr['is_day'], 1) == 1,
      timeIso: (curr['time'] ?? '').toString(),
    );

    final hTimes = (hourlyMap['time'] as List?) ?? [];
    final hTemps = (hourlyMap['temperature_2m'] as List?) ?? [];
    final hProbs = (hourlyMap['precipitation_probability'] as List?) ?? [];
    final hRains = (hourlyMap['precipitation'] as List?) ?? [];
    final hCodes = (hourlyMap['weather_code'] as List?) ?? [];

    final nowPrefix = current.timeIso.length >= 13
        ? current.timeIso.substring(0, 13)
        : '';
    var startIdx = 0;
    if (nowPrefix.isNotEmpty) {
      final found = hTimes.indexWhere((t) => t.toString().startsWith(nowPrefix));
      if (found >= 0) startIdx = found;
    }

    final hourly = <HourlyPoint>[];
    for (var i = startIdx; i < hTimes.length && hourly.length < 24; i++) {
      hourly.add(
        HourlyPoint(
          timeIso: hTimes[i].toString(),
          tempC: i < hTemps.length ? _d(hTemps[i]) : current.tempC,
          rainProb: i < hProbs.length ? _i(hProbs[i]) : 0,
          rainMm: i < hRains.length ? _d(hRains[i]) : 0,
          weatherCode: i < hCodes.length ? _i(hCodes[i]) : current.weatherCode,
        ),
      );
    }

    final dTimes = (dailyMap['time'] as List?) ?? [];
    final dCodes = (dailyMap['weather_code'] as List?) ?? [];
    final dMax = (dailyMap['temperature_2m_max'] as List?) ?? [];
    final dMin = (dailyMap['temperature_2m_min'] as List?) ?? [];
    final dRain = (dailyMap['precipitation_sum'] as List?) ?? [];
    final dProb = (dailyMap['precipitation_probability_max'] as List?) ?? [];
    final dGust = (dailyMap['wind_gusts_10m_max'] as List?) ?? [];
    final dUv = (dailyMap['uv_index_max'] as List?) ?? [];
    final dRise = (dailyMap['sunrise'] as List?) ?? [];
    final dSet = (dailyMap['sunset'] as List?) ?? [];

    final daily = <DailyForecast>[];
    for (var i = 0; i < dTimes.length && i < 7; i++) {
      daily.add(
        DailyForecast(
          date: dTimes[i].toString(),
          weatherCode: i < dCodes.length ? _i(dCodes[i]) : 0,
          maxC: i < dMax.length ? _d(dMax[i]) : 0,
          minC: i < dMin.length ? _d(dMin[i]) : 0,
          rainMm: i < dRain.length ? _d(dRain[i]) : 0,
          rainProbMax: i < dProb.length ? _i(dProb[i]) : 0,
          windGustMax: i < dGust.length ? _d(dGust[i]) : 0,
          uvMax: i < dUv.length ? _d(dUv[i]) : 0,
          sunrise: i < dRise.length ? dRise[i].toString() : '',
          sunset: i < dSet.length ? dSet[i].toString() : '',
        ),
      );
    }

    final aq = AirQualityData(
      usAqi: aqCurr['us_aqi'] is num ? (aqCurr['us_aqi'] as num).round() : null,
      pm25: aqCurr['pm2_5'] is num ? (aqCurr['pm2_5'] as num).toDouble() : null,
      pm10: aqCurr['pm10'] is num ? (aqCurr['pm10'] as num).toDouble() : null,
    );

    final fetchedEpoch = (meta['fetched_at'] as num?)?.toDouble();
    final fetchedAt = fetchedEpoch != null
        ? DateTime.fromMillisecondsSinceEpoch((fetchedEpoch * 1000).round())
        : DateTime.now();

    return WeatherBundle(
      current: current,
      hourly: hourly,
      daily: daily,
      airQuality: aq,
      provider: (meta['provider'] ?? 'Open-Meteo').toString(),
      modelLabel: (meta['model_label'] ?? meta['model'] ?? '').toString(),
      fromCache: fromCache,
      fetchedAt: fetchedAt,
    );
  }
}

class DmhAlert {
  final String id;
  final String type;
  final bool active;
  final String titleMy;
  final String titleEn;
  final String summaryMy;
  final String summaryEn;
  final String url;
  final List<String> regions;

  const DmhAlert({
    required this.id,
    required this.type,
    required this.active,
    required this.titleMy,
    required this.titleEn,
    required this.summaryMy,
    required this.summaryEn,
    required this.url,
    required this.regions,
  });

  String title(bool isMy) =>
      isMy ? (titleMy.isNotEmpty ? titleMy : titleEn) : (titleEn.isNotEmpty ? titleEn : titleMy);

  String summary(bool isMy) => isMy
      ? (summaryMy.isNotEmpty ? summaryMy : summaryEn)
      : (summaryEn.isNotEmpty ? summaryEn : summaryMy);

  factory DmhAlert.fromJson(Map<String, dynamic> j) {
    final t = j['title'];
    final s = j['summary'];
    return DmhAlert(
      id: (j['id'] ?? '').toString(),
      type: (j['type'] ?? 'other').toString(),
      active: j['active'] == true,
      titleMy: t is Map ? (t['my'] ?? '').toString() : (t ?? '').toString(),
      titleEn: t is Map ? (t['en'] ?? '').toString() : (t ?? '').toString(),
      summaryMy: s is Map ? (s['my'] ?? '').toString() : (s ?? '').toString(),
      summaryEn: s is Map ? (s['en'] ?? '').toString() : (s ?? '').toString(),
      url: (j['url'] ?? 'https://www.moezala.gov.mm/').toString(),
      regions: ((j['regions'] as List?) ?? []).map((e) => e.toString()).toList(),
    );
  }
}

class ForecastAlert {
  final String kind;
  final String level;
  final String date;
  final double value;
  final String unit;
  final String titleMy;
  final String titleEn;
  final String detailMy;
  final String detailEn;

  const ForecastAlert({
    required this.kind,
    required this.level,
    required this.date,
    required this.value,
    required this.unit,
    required this.titleMy,
    required this.titleEn,
    required this.detailMy,
    required this.detailEn,
  });

  String title(bool isMy) => isMy ? titleMy : titleEn;
  String detail(bool isMy) => isMy ? detailMy : detailEn;

  factory ForecastAlert.fromJson(Map<String, dynamic> j) {
    final t = j['title'] is Map ? j['title'] as Map : {'my': j['title'], 'en': j['title']};
    final d = j['detail'] is Map ? j['detail'] as Map : {'my': j['detail'], 'en': j['detail']};
    return ForecastAlert(
      kind: (j['kind'] ?? '').toString(),
      level: (j['level'] ?? 'watch').toString(),
      date: (j['date'] ?? '').toString(),
      value: j['value'] is num
          ? (j['value'] as num).toDouble()
          : double.tryParse('${j['value'] ?? ''}') ?? 0,
      unit: (j['unit'] ?? '').toString(),
      titleMy: (t['my'] ?? '').toString(),
      titleEn: (t['en'] ?? '').toString(),
      detailMy: (d['my'] ?? '').toString(),
      detailEn: (d['en'] ?? '').toString(),
    );
  }
}

class HazardItem {
  final String id;
  final String source;
  final String kind;
  final String level;
  final String title;
  final double? magnitude;
  final int? distanceKm;
  final String url;

  const HazardItem({
    required this.id,
    required this.source,
    required this.kind,
    required this.level,
    required this.title,
    this.magnitude,
    this.distanceKm,
    this.url = '',
  });

  factory HazardItem.fromJson(Map<String, dynamic> j) {
    return HazardItem(
      id: (j['id'] ?? '').toString(),
      source: (j['source'] ?? '').toString(),
      kind: (j['kind'] ?? '').toString(),
      level: (j['level'] ?? 'info').toString(),
      title: (j['title'] ?? '').toString(),
      magnitude: j['magnitude'] is num
          ? (j['magnitude'] as num).toDouble()
          : double.tryParse('${j['magnitude'] ?? ''}'),
      distanceKm: j['distance_km'] is num
          ? (j['distance_km'] as num).round()
          : double.tryParse('${j['distance_km'] ?? ''}')?.round(),
      url: (j['url'] ?? '').toString(),
    );
  }
}

class RiverTrend {
  final double today;
  final double peak;
  final String unit;
  final String source;

  const RiverTrend({
    required this.today,
    required this.peak,
    required this.unit,
    required this.source,
  });

  factory RiverTrend.fromJson(Map<String, dynamic> j) {
    return RiverTrend(
      today: j['today'] is num
          ? (j['today'] as num).toDouble()
          : double.tryParse('${j['today'] ?? ''}') ?? 0,
      peak: j['peak'] is num
          ? (j['peak'] as num).toDouble()
          : double.tryParse('${j['peak'] ?? ''}') ?? 0,
      unit: (j['unit'] ?? 'm³/s').toString(),
      source: (j['source'] ?? 'GloFAS').toString(),
    );
  }
}

class AlertsBundle {
  final List<DmhAlert> dmhAlerts;
  final List<ForecastAlert> forecastAlerts;
  final List<HazardItem> nearbyHazards;
  final RiverTrend? riverTrend;
  final String dmhStatusText;
  final bool dmhStale;

  const AlertsBundle({
    required this.dmhAlerts,
    required this.forecastAlerts,
    required this.nearbyHazards,
    this.riverTrend,
    this.dmhStatusText = '',
    this.dmhStale = false,
  });
}

class HospitalItem {
  final String name;
  final String nameEn;
  final String level;
  final int? beds;
  final String township;
  final double distanceKm;
  final double? lat;
  final double? lon;
  final String confidence;

  const HospitalItem({
    required this.name,
    required this.nameEn,
    required this.level,
    this.beds,
    required this.township,
    required this.distanceKm,
    this.lat,
    this.lon,
    required this.confidence,
  });

  factory HospitalItem.fromJson(Map<String, dynamic> j) {
    return HospitalItem(
      name: (j['name'] ?? j['name_en'] ?? 'Hospital').toString(),
      nameEn: (j['name_en'] ?? '').toString(),
      level: (j['level'] ?? j['level_en'] ?? '').toString(),
      beds: j['beds'] is num
          ? (j['beds'] as num).round()
          : int.tryParse('${j['beds'] ?? ''}'),
      township: (j['township'] ?? j['township_en'] ?? '').toString(),
      distanceKm: j['distance_km'] is num
          ? (j['distance_km'] as num).toDouble()
          : double.tryParse('${j['distance_km'] ?? ''}') ?? 0,
      lat: j['latitude'] is num
          ? (j['latitude'] as num).toDouble()
          : double.tryParse('${j['latitude'] ?? ''}'),
      lon: j['longitude'] is num
          ? (j['longitude'] as num).toDouble()
          : double.tryParse('${j['longitude'] ?? ''}'),
      confidence: (j['confidence'] ?? '').toString(),
    );
  }
}

class CropItem {
  final String id;
  final String nameMy;
  final String nameEn;
  final List<String> zones;
  final String plantMonths;
  final String harvestMonths;

  const CropItem({
    required this.id,
    required this.nameMy,
    required this.nameEn,
    required this.zones,
    required this.plantMonths,
    required this.harvestMonths,
  });

  String label(bool isMy) => isMy ? nameMy : nameEn;

  static String _fmtRanges(dynamic raw) {
    if (raw is! List) return '-';
    final parts = <String>[];
    for (final item in raw) {
      if (item is List && item.length >= 2) {
        parts.add('${item[0]}–${item[1]} လ');
      } else if (item is List && item.length == 1) {
        parts.add('${item[0]} လ');
      }
    }
    return parts.isEmpty ? '-' : parts.join(', ');
  }

  factory CropItem.fromJson(Map<String, dynamic> j) {
    return CropItem(
      id: (j['id'] ?? '').toString(),
      nameMy: (j['my'] ?? j['en'] ?? '').toString(),
      nameEn: (j['en'] ?? j['my'] ?? '').toString(),
      zones: ((j['zones'] as List?) ?? []).map((e) => e.toString()).toList(),
      plantMonths: _fmtRanges(j['plant']),
      harvestMonths: _fmtRanges(j['harvest']),
    );
  }
}

class AgriBundle {
  final String? zoneId;
  final String zoneNameMy;
  final String zoneNameEn;
  final List<CropItem> crops;

  const AgriBundle({
    this.zoneId,
    required this.zoneNameMy,
    required this.zoneNameEn,
    required this.crops,
  });

  String zoneLabel(bool isMy) =>
      isMy ? (zoneNameMy.isNotEmpty ? zoneNameMy : zoneNameEn) : (zoneNameEn.isNotEmpty ? zoneNameEn : zoneNameMy);
}

class AppUpdateInfo {
  final String latestVersion;
  final String downloadUrl;
  final String notes;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.downloadUrl,
    required this.notes,
  });
}
