import 'package:flutter/material.dart';
import '../models/weather_models.dart';
import '../services/native_bridge.dart';
import '../services/safeguard_api_service.dart';

class HospitalsTab extends StatelessWidget {
  final List<HospitalItem> hospitals;
  final bool isMy;
  final VoidCallback onCheckUpdate;

  const HospitalsTab({
    super.key,
    required this.hospitals,
    required this.isMy,
    required this.onCheckUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        Text(
          isMy ? 'အနီးဆုံး ပြည်သူ့ဆေးရုံများ (MIMU)' : 'Nearest Public Hospitals (MIMU)',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        const SizedBox(height: 8),
        if (hospitals.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2ECE6)),
            ),
            child: Text(
              isMy
                  ? 'အနီးဆုံးဆေးရုံစာရင်း မရရှိသေးပါ။ အင်တာနက်ဖွင့်ပြီး Refresh ဆွဲကြည့်ပါ။'
                  : 'No hospital records loaded yet. Pull to refresh online.',
              style: const TextStyle(fontSize: 13),
            ),
          )
        else
          for (final h in hospitals)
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
                  backgroundColor: Color(0xFFFEF2F2),
                  child: Icon(Icons.local_hospital, color: Color(0xFFB91C1C)),
                ),
                title: Text(
                  h.name,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: Text(
                  '${h.distanceKm} km • ${h.township}${h.beds != null ? ' • ${h.beds} beds' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: (h.lat != null && h.lon != null)
                    ? IconButton(
                        tooltip: 'Maps',
                        icon: const Icon(Icons.directions_outlined, color: Color(0xFF0D5C2E)),
                        onPressed: () => NativeBridge.openUrl(
                          'https://maps.google.com/?q=${h.lat},${h.lon}',
                        ),
                      )
                    : null,
              ),
            ),

        const SizedBox(height: 16),
        Text(
          isMy ? 'တရားဝင် ရင်းမြစ်များနှင့် App အချက်အလက်' : 'Official Sources & App Info',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2ECE6)),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.public, color: Color(0xFF0D5C2E)),
                title: const Text('DMH (မိုးလေဝသနှင့် ဇလဗေဒ)'),
                subtitle: const Text('moezala.gov.mm'),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => NativeBridge.openUrl('https://www.moezala.gov.mm/'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.water_outlined, color: Color(0xFF0B69A3)),
                title: const Text('Google Flood Hub'),
                subtitle: const Text('sites.research.google/floods'),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => NativeBridge.openUrl('https://sites.research.google/floods/'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.language, color: Color(0xFF0D5C2E)),
                title: Text(isMy ? 'SafeGuard Myanmar Website ဖွင့်ရန်' : 'Open Web Dashboard'),
                subtitle: const Text('safeguard-myanmar.vercel.app'),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => NativeBridge.openUrl('https://safeguard-myanmar.vercel.app/'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.system_update_outlined, color: Color(0xFF0D5C2E)),
                title: Text(isMy ? 'App Update စစ်ဆေးရန်' : 'Check for App Update'),
                subtitle: Text('Native Flutter v${SafeGuardApiService.currentVersion}'),
                trailing: const Icon(Icons.refresh, size: 18),
                onTap: onCheckUpdate,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
