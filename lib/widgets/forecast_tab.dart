import 'package:flutter/material.dart';
import '../models/weather_models.dart';

class ForecastTab extends StatelessWidget {
  final WeatherBundle? weather;
  final bool isMy;

  const ForecastTab({
    super.key,
    required this.weather,
    required this.isMy,
  });

  @override
  Widget build(BuildContext context) {
    final days = weather?.daily ?? [];
    if (days.isEmpty) {
      return Center(
        child: Text(isMy ? '၇ ရက် ခန့်မှန်းချက် မရှိသေးပါ' : 'No 7-day forecast yet'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      itemCount: days.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final d = days[i];
        final info = WeatherCodeInfo.fromCode(d.weatherCode);
        final rise = d.sunrise.length >= 16 ? d.sunrise.substring(11, 16) : '';
        final setT = d.sunset.length >= 16 ? d.sunset.substring(11, 16) : '';

        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: i == 0 ? const Color(0xFFE9F6EE) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: i == 0
                  ? const Color(0xFF0D5C2E).withValues(alpha: 0.45)
                  : const Color(0xFFE2ECE6),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(info.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i == 0
                              ? (isMy ? 'ယနေ့ (${d.date})' : 'Today (${d.date})')
                              : d.date,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          info.label(isMy),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4A6355),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${d.maxC.round()}° / ${d.minC.round()}°',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF11261A),
                        ),
                      ),
                      Text(
                        '💧 ${d.rainProbMax}% • ${d.rainMm.toStringAsFixed(1)} mm',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF0B69A3),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '💨 ${d.windGustMax.round()} km/h',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  Text(
                    '☀️ UV ${d.uvMax.toStringAsFixed(1)}',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  if (rise.isNotEmpty && setT.isNotEmpty)
                    Text(
                      '🌅 $rise  🌇 $setT',
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
