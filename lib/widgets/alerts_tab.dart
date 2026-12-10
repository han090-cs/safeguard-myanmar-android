import 'package:flutter/material.dart';
import '../models/weather_models.dart';
import '../services/native_bridge.dart';

class AlertsTab extends StatelessWidget {
  final AlertsBundle? alerts;
  final bool isMy;

  const AlertsTab({
    super.key,
    required this.alerts,
    required this.isMy,
  });

  @override
  Widget build(BuildContext context) {
    final dmh = alerts?.dmhAlerts ?? [];
    final fa = alerts?.forecastAlerts ?? [];
    final hz = alerts?.nearbyHazards ?? [];
    final river = alerts?.riverTrend;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        // Offline Emergency Dialer Bar
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isMy ? 'အရေးပေါ် ဖုန်းနံပါတ်များ (Offline)' : 'Emergency Hotlines (Offline)',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xFFB91C1C),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _callBtn(isMy ? 'မီးသတ် ၁၉၁' : 'Fire 191', '191'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _callBtn(isMy ? 'လူနာ ၁၉၂' : 'EMS 192', '192'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _callBtn(isMy ? 'ရဲ ၁၉၉' : 'Police 199', '199'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        _header(isMy ? '၁။ DMH တရားဝင် သတိပေးချက်များ' : '1. Official DMH Warnings'),
        const SizedBox(height: 8),
        if (dmh.isEmpty)
          _emptyCard(
            isMy
                ? 'တရားဝင် DMH သတိပေးချက် အသစ်မတွေ့ပါ။ နောက်ဆုံးသတင်းကို moezala.gov.mm တွင် တိုက်ရိုက်စစ်ဆေးနိုင်ပါသည်။'
                : 'No official DMH warnings currently listed. Check moezala.gov.mm directly for live bulletins.',
            actionLabel: 'moezala.gov.mm',
            onAction: () => NativeBridge.openUrl('https://www.moezala.gov.mm/'),
          )
        else
          for (final a in dmh)
            Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: a.active ? const Color(0xFFB91C1C) : const Color(0xFFE2ECE6),
                ),
              ),
              child: ListTile(
                title: Text(
                  a.title(isMy),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  a.summary(isMy).isNotEmpty ? a.summary(isMy) : a.regions.join(', '),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_new, size: 18),
                  onPressed: () => NativeBridge.openUrl(a.url),
                ),
              ),
            ),

        const SizedBox(height: 16),
        _header(isMy ? '၂။ ၃ ရက်အတွင်း မိုး/လေ ခန့်မှန်းသတိပေးချက်' : '2. 3-Day Forecast Threshold Alerts'),
        const SizedBox(height: 8),
        if (fa.isEmpty)
          _emptyCard(
            isMy
                ? 'နောက် ၃ ရက်အတွင်း မိုးသည်းထန်ခြင်း သို့မဟုတ် လေပြင်းတိုက်ခြင်း သတ်မှတ်ချက် ကျော်လွန်မှု မတွေ့ပါ။'
                : 'No heavy rain, strong gust, or high wave threshold exceeded in the next 3 days.',
          )
        else
          for (final f in fa)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF59E0B)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.thunderstorm_outlined, color: Color(0xFFB45309)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.title(isMy),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${f.detail(isMy)}: ${f.value} ${f.unit} (${f.date})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

        const SizedBox(height: 16),
        _header(isMy ? '၃။ ဒေသတွင်း ငလျင်/မုန်တိုင်းနှင့် မြစ်ရေအခြေအနေ' : '3. Regional Hazards & River Trend'),
        const SizedBox(height: 8),
        if (river != null)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2ECE6)),
            ),
            child: Row(
              children: [
                const Icon(Icons.waves, color: Color(0xFF0B69A3)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMy ? 'မြစ်ရေစီးဆင်းမှု (GloFAS)' : 'River Discharge (GloFAS)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Today: ${river.today} ${river.unit} • Peak: ${river.peak} ${river.unit}',
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (hz.isEmpty)
          _emptyCard(
            isMy
                ? 'အနီးတဝိုက်တွင် USGS ငလျင်နှင့် GDACS သဘာဝဘေး သတင်းအသစ် မတွေ့ပါ။'
                : 'No nearby USGS earthquakes or GDACS disaster events reported.',
          )
        else
          for (final item in hz)
            Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2ECE6)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE5F5EC),
                  child: Text(
                    item.kind == 'earthquake' ? '🌎' : '🌀',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                subtitle: Text(
                  '${item.source}${item.magnitude != null ? ' • M${item.magnitude}' : ''}${item.distanceKm != null ? ' • ${item.distanceKm} km' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: item.url.startsWith('http')
                    ? () => NativeBridge.openUrl(item.url)
                    : null,
              ),
            ),
      ],
    );
  }

  Widget _callBtn(String label, String number) {
    return FilledButton.tonal(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFB91C1C),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFFCA5A5)),
        ),
      ),
      onPressed: () => NativeBridge.dialPhone(number),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Widget _header(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: Color(0xFF11261A),
      ),
    );
  }

  Widget _emptyCard(String text, {String? actionLabel, VoidCallback? onAction}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF334E3F))),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 6),
            TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onAction,
              icon: const Icon(Icons.open_in_new, size: 15),
              label: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }
}
