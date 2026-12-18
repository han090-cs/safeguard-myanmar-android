import 'package:flutter/material.dart';
import '../models/weather_models.dart';
import '../services/native_bridge.dart';

class AgriTab extends StatelessWidget {
  final WeatherBundle? weather;
  final AgriBundle? agri;
  final bool isMy;

  const AgriTab({
    super.key,
    required this.weather,
    required this.agri,
    required this.isMy,
  });

  @override
  Widget build(BuildContext context) {
    final next3 = (weather?.daily ?? []).take(3).toList();
    final rain3d = next3.fold<double>(0, (sum, d) => sum + d.rainMm);
    final maxHeat = next3.isEmpty
        ? 0.0
        : next3.map((d) => d.maxC).reduce((a, b) => a > b ? a : b);
    final maxGust = next3.isEmpty
        ? 0.0
        : next3.map((d) => d.windGustMax).reduce((a, b) => a > b ? a : b);

    final hasData = next3.isNotEmpty;
    final sprayOk = hasData && rain3d < 5 && maxGust < 25;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        // Agro-Zone & 3-Day Field Conditions
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE9F6EE),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF0D5C2E).withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.eco_outlined, color: Color(0xFF0D5C2E)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      agri?.zoneLabel(isMy) ??
                          (isMy ? 'စိုက်ပျိုးရေး ရာသီဥတု အနှစ်ချုပ်' : 'Field Weather Summary'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFF0D5C2E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _chipStat(
                      isMy ? '၃ ရက် မိုးစုစုပေါင်း' : '3-Day Rain',
                      '${rain3d.toStringAsFixed(1)} mm',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _chipStat(
                      isMy ? 'အမြင့်ဆုံးအပူ' : 'Peak Temp',
                      '${maxHeat.round()}°C',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _chipStat(
                      isMy ? 'ဆေးဖျန်းရန်' : 'Spray Window',
                      !hasData
                          ? (isMy ? 'မသိရ' : 'Unknown')
                          : sprayOk
                              ? (isMy ? 'သင့်တော်' : 'Good')
                              : (isMy ? 'သတိပြု' : 'Caution'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Leaf Check AI Card (opens SafeGuard ONNX Leaf Scanner in browser)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2ECE6)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F5EC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: Color(0xFF0D5C2E)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMy ? 'အရွက်ရောဂါ စစ်ဆေးရန် (Leaf AI)' : 'Leaf Disease Check (AI)',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isMy
                          ? 'စပါး၊ အာလူးနှင့် ဘူး/ဖရုံ အရွက်ဓာတ်ပုံများကို ONNX AI ဖြင့် စစ်ဆေးပါ'
                          : 'Inspect rice, potato & cucurbit leaf photos with SafeGuard ONNX AI',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: () =>
                    NativeBridge.openUrl('https://safeguard-myanmar.vercel.app/#lab'),
                child: Text(isMy ? 'ဖွင့်မည်' : 'Open'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        Text(
          isMy ? 'ဒေသအလိုက် သီးနှံပြက္ခဒိန်' : 'Regional Crop Calendar',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        const SizedBox(height: 8),
        if (agri == null || agri!.crops.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2ECE6)),
            ),
            child: Text(
              isMy ? 'သီးနှံအချက်အလက်များ ရယူနေဆဲဖြစ်ပါသည်။' : 'Crop calendar unavailable offline.',
              style: const TextStyle(fontSize: 13),
            ),
          )
        else
          for (final crop in agri!.crops)
            Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2ECE6)),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE5F5EC),
                  child: Icon(Icons.grass, color: Color(0xFF0D5C2E)),
                ),
                title: Text(
                  crop.label(isMy),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  isMy
                      ? 'စိုက်ပျိုးချိန်: ${crop.plantMonths} • ရိတ်သိမ်းချိန်: ${crop.harvestMonths}'
                      : 'Plant: ${crop.plantMonths} • Harvest: ${crop.harvestMonths}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
      ],
    );
  }

  Widget _chipStat(String label, String val) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
