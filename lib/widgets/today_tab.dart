import 'package:flutter/material.dart';
import '../models/weather_models.dart';
import '../services/native_bridge.dart';

class TodayTab extends StatelessWidget {
  final PlaceLocation location;
  final WeatherBundle? weather;
  final AlertsBundle? alerts;
  final bool isMy;
  final VoidCallback onOpenAlerts;

  const TodayTab({
    super.key,
    required this.location,
    required this.weather,
    required this.alerts,
    required this.isMy,
    required this.onOpenAlerts,
  });

  @override
  Widget build(BuildContext context) {
    final w = weather;
    if (w == null) {
      return Center(
        child: Text(isMy ? 'ဒေတာ ရယူနေသည်...' : 'Loading weather...'),
      );
    }

    final curr = w.current;
    final codeInfo = WeatherCodeInfo.fromCode(curr.weatherCode);
    final todayDaily = w.daily.isNotEmpty ? w.daily.first : null;
    final activeDmh = (alerts?.dmhAlerts ?? []).where((a) => a.active).toList();
    final forecastAlerts = alerts?.forecastAlerts ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (w.fromCache)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7E6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF3D28B)),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_off, size: 16, color: Color(0xFF9A6700)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isMy
                        ? 'အင်တာနက်မရှိသဖြင့် နောက်ဆုံးသိမ်းထားသော ဒေတာကို ပြသနေပါသည်'
                        : 'Offline — showing last saved weather',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7A5200)),
                  ),
                ),
              ],
            ),
          ),

        // Hero Weather Card — crisp, readable, above the fold
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D5C2E), Color(0xFF177B42)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x260D5C2E),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${curr.tempC.round()}°',
                          style: const TextStyle(
                            fontSize: 56,
                            height: 1.0,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          codeInfo.label(isMy),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isMy
                              ? 'ခံစားရအပူချိန် ${curr.feelsLikeC.round()}°C${todayDaily != null ? ' • ${todayDaily.minC.round()}°/${todayDaily.maxC.round()}°' : ''}'
                              : 'Feels like ${curr.feelsLikeC.round()}°C${todayDaily != null ? ' • L ${todayDaily.minC.round()}° / H ${todayDaily.maxC.round()}°' : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFD6F5E3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      codeInfo.emoji,
                      style: const TextStyle(fontSize: 36),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _heroStat(
                      Icons.water_drop_outlined,
                      '${curr.humidity}%',
                      isMy ? 'စိုထိုင်းဆ' : 'Humidity',
                    ),
                    _heroStat(
                      Icons.air,
                      '${curr.windKmh.round()} km/h',
                      isMy ? 'လေတိုက်နှုန်း' : 'Wind',
                    ),
                    _heroStat(
                      Icons.umbrella_outlined,
                      '${todayDaily?.rainProbMax ?? 0}%',
                      isMy ? 'မိုးရွာနိုင်ခြေ' : 'Rain',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Official DMH & Priority Card
        _buildPriorityCard(activeDmh, forecastAlerts),

        const SizedBox(height: 14),

        // 24-Hour Horizontal Strip
        if (w.hourly.isNotEmpty) ...[
          _sectionHeader(isMy ? 'နောက် ၂၄ နာရီ' : 'Next 24 Hours'),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: w.hourly.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final h = w.hourly[i];
                final info = WeatherCodeInfo.fromCode(h.weatherCode);
                final hourLabel = h.timeIso.length >= 16
                    ? h.timeIso.substring(11, 16)
                    : h.timeIso;
                return Container(
                  width: 72,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    color: i == 0 ? const Color(0xFFE5F5EC) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: i == 0
                          ? const Color(0xFF0D5C2E)
                          : const Color(0xFFE2ECE6),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        i == 0 ? (isMy ? 'ယခု' : 'Now') : hourLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4A6355),
                        ),
                      ),
                      Text(info.emoji, style: const TextStyle(fontSize: 22)),
                      Text(
                        '${h.tempC.round()}°',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${h.rainProb}%',
                        style: TextStyle(
                          fontSize: 11,
                          color: h.rainProb >= 40
                              ? const Color(0xFF0B69A3)
                              : Colors.black45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 2x2 Metrics Grid
        _sectionHeader(isMy ? 'လေထုနှင့် ပတ်ဝန်းကျင်' : 'Atmosphere & Air'),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _metricTile(
              icon: Icons.masks_outlined,
              label: isMy ? 'လေထု (US AQI)' : 'Air Quality',
              value: w.airQuality.usAqi != null ? '${w.airQuality.usAqi}' : '—',
              sub: _aqiLabel(w.airQuality.usAqi),
            ),
            _metricTile(
              icon: Icons.wb_sunny_outlined,
              label: isMy ? 'UV အညွှန်း' : 'UV Max',
              value: todayDaily != null ? todayDaily.uvMax.toStringAsFixed(1) : '—',
              sub: _uvLabel(todayDaily?.uvMax ?? 0),
            ),
            _metricTile(
              icon: Icons.speed_outlined,
              label: isMy ? 'လေဖိအား' : 'Pressure',
              value: '${curr.pressureHpa.round()} hPa',
              sub: isMy ? 'ပင်လယ်ရေမျက်နှာပြင်' : 'Sea level',
            ),
            _metricTile(
              icon: Icons.visibility_outlined,
              label: isMy ? 'မြင်ကွင်း' : 'Visibility',
              value: '${curr.visibilityKm.toStringAsFixed(1)} km',
              sub: curr.visibilityKm >= 8
                  ? (isMy ? 'ကြည်လင်' : 'Clear')
                  : (isMy ? 'မြူ/မိုးရှိ' : 'Reduced'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Dynamic Health & Safety Guidance
        _buildHealthGuidanceCard(curr, todayDaily, w.airQuality),

        const SizedBox(height: 14),
        Center(
          child: Text(
            '${w.provider}${w.modelLabel.isNotEmpty ? ' • ${w.modelLabel}' : ''}',
            style: const TextStyle(fontSize: 11, color: Colors.black45),
          ),
        ),
      ],
    );
  }

  Widget _heroStat(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, size: 17, color: const Color(0xFFD6F5E3)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFC5EBD4),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Color(0xFF11261A),
      ),
    );
  }

  Widget _metricTile({
    required IconData icon,
    required String label,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: const Color(0xFF0D5C2E)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4A6355),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF11261A),
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityCard(
    List<DmhAlert> activeDmh,
    List<ForecastAlert> forecastAlerts,
  ) {
    final hasOfficial = activeDmh.isNotEmpty;
    final hasForecast = forecastAlerts.isNotEmpty;
    final accent = hasOfficial
        ? const Color(0xFFB91C1C)
        : (hasForecast ? const Color(0xFFB45309) : const Color(0xFF0D5C2E));
    final bg = hasOfficial
        ? const Color(0xFFFEF2F2)
        : (hasForecast ? const Color(0xFFFFFBEB) : Colors.white);

    return InkWell(
      onTap: onOpenAlerts,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasOfficial
                      ? Icons.warning_amber_rounded
                      : (hasForecast ? Icons.info_outline : Icons.verified_user_outlined),
                  color: accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasOfficial
                        ? (isMy ? 'DMH တရားဝင် သတိပေးချက်' : 'Official DMH Warning')
                        : (hasForecast
                            ? (isMy ? 'ရာသီဥတု သတိထားရန်' : 'Forecast Advisory')
                            : (isMy ? 'DMH သတိပေးချက် အခြေအနေ' : 'DMH Alert Status')),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: accent,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18, color: Colors.black45),
              ],
            ),
            const SizedBox(height: 8),
            if (hasOfficial)
              Text(
                activeDmh.first.title(isMy),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              )
            else if (hasForecast)
              Text(
                '${forecastAlerts.first.title(isMy)} (${forecastAlerts.first.value} ${forecastAlerts.first.unit} • ${forecastAlerts.first.date})',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              )
            else
              Text(
                alerts?.dmhStale == true
                    ? (isMy
                        ? 'DMH ဆာဗာကို မကြာသေးခင်က မစစ်ရသေးပါ။ တရားဝင်သတင်းအတွက် moezala.gov.mm တွင် တိုက်ရိုက်ကြည့်ပါ။'
                        : 'DMH feed was not checked recently. Verify directly on moezala.gov.mm.')
                    : (isMy
                        ? 'လက်ရှိတွင် ဤဒေသအတွက် တရားဝင် DMH သတိပေးချက် အသစ်မတွေ့ပါ။'
                        : 'No active official DMH warning currently listed for this region.'),
                style: const TextStyle(fontSize: 13, color: Color(0xFF334E3F)),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => NativeBridge.openUrl('https://www.moezala.gov.mm/'),
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text('moezala.gov.mm', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthGuidanceCard(
    CurrentWeather curr,
    DailyForecast? today,
    AirQualityData aq,
  ) {
    final tips = <String>[];
    if (curr.feelsLikeC >= 35) {
      tips.add(isMy
          ? 'အပူချိန်မြင့်မားသဖြင့် ရေများများသောက်ပြီး နေ့လယ်ပိုင်း အရိပ်ထဲနေပါ။'
          : 'High heat stress — hydrate well and avoid midday sun.');
    } else if (curr.feelsLikeC >= 29) {
      tips.add(isMy
          ? 'နေ့ခင်းပိုင်း အပူရှိန်မြင့်နိုင်သဖြင့် ရေဓာတ်မခမ်းအောင် ဂရုစိုက်ပါ။'
          : 'Warm daytime conditions — stay hydrated outdoors.');
    }
    if ((today?.rainProbMax ?? 0) >= 50 || (today?.rainMm ?? 0) >= 10) {
      tips.add(isMy
          ? 'မိုးရွာနိုင်ခြေမြင့်သဖြင့် အပြင်ထွက်လျှင် ထီး/မိုးကာ ဆောင်သွားပါ။'
          : 'Rain likely today — carry rain gear.');
    }
    if ((today?.uvMax ?? 0) >= 8) {
      tips.add(isMy
          ? 'UV အညွှန်းမြင့်မားသဖြင့် ဦးထုပ်/နေကာမျက်မှန် သုံးပါ။'
          : 'Very high UV — wear sun protection between 10 AM and 3 PM.');
    }
    if ((aq.usAqi ?? 0) >= 100) {
      tips.add(isMy
          ? 'လေထုအရည်အသွေး ကျဆင်းနေသဖြင့် ပြင်ပလှုပ်ရှားမှုလျှော့ပြီး Mask တပ်ပါ။'
          : 'Elevated air pollution — sensitive groups should wear a mask outdoors.');
    }
    if (tips.isEmpty) {
      tips.add(isMy
          ? 'ယနေ့ ရာသီဥတု ပုံမှန်သာယာနေပါသည်။ ပုံမှန်အတိုင်း သွားလာနိုင်ပါသည်။'
          : 'Comfortable weather conditions today for normal outdoor activities.');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.health_and_safety_outlined,
                  size: 18, color: Color(0xFF0D5C2E)),
              const SizedBox(width: 8),
              Text(
                isMy ? 'ကျန်းမာရေးနှင့် နေ့စဉ်လမ်းညွှန်' : 'Health & Daily Guidance',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final t in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(t, style: const TextStyle(fontSize: 13, height: 1.4)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _aqiLabel(int? aqi) {
    if (aqi == null) return isMy ? 'ဒေတာမရှိ' : 'N/A';
    if (aqi <= 50) return isMy ? 'ကောင်းမွန်' : 'Good';
    if (aqi <= 100) return isMy ? 'သင့်တင့်' : 'Moderate';
    if (aqi <= 150) return isMy ? 'သတိထားရန်' : 'Sensitive';
    return isMy ? 'မကောင်းပါ' : 'Unhealthy';
  }

  String _uvLabel(double uv) {
    if (uv < 3) return isMy ? 'နိမ့်' : 'Low';
    if (uv < 6) return isMy ? 'အလယ်အလတ်' : 'Moderate';
    if (uv < 8) return isMy ? 'မြင့်' : 'High';
    return isMy ? 'အလွန်မြင့်' : 'Very High';
  }
}
