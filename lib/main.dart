import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/weather_models.dart';
import 'services/native_bridge.dart';
import 'services/safeguard_api_service.dart';
import 'widgets/agri_tab.dart';
import 'widgets/alerts_tab.dart';
import 'widgets/forecast_tab.dart';
import 'widgets/hospitals_tab.dart';
import 'widgets/today_tab.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SafeGuardMyanmarApp());
}

class SafeGuardMyanmarApp extends StatelessWidget {
  const SafeGuardMyanmarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'မှီခိုရာ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D5C2E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F8F5),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFFDDF3E5),
        ),
      ),
      home: const SafeGuardHome(),
    );
  }
}

class SafeGuardHome extends StatefulWidget {
  const SafeGuardHome({super.key});

  @override
  State<SafeGuardHome> createState() => _SafeGuardHomeState();
}

class _SafeGuardHomeState extends State<SafeGuardHome> {
  final _api = SafeGuardApiService();

  PlaceLocation _location = PlaceLocation.mandalay;
  WeatherBundle? _weather;
  AlertsBundle? _alerts;
  AgriBundle? _agri;
  List<HospitalItem> _hospitals = [];
  AppUpdateInfo? _update;

  int _tab = 0;
  int _refreshGen = 0;
  bool _isMy = true;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLoc = prefs.getString('sg_selected_loc');
    final savedLang = prefs.getString('sg_lang');
    if (savedLang == 'en') _isMy = false;
    if (savedLoc != null && savedLoc.isNotEmpty) {
      try {
        _location = PlaceLocation.fromJson(
          jsonDecode(savedLoc) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    if (mounted) setState(() {});
    await _refreshAll();
    _checkUpdates(silent: true);
  }

  Future<void> _selectLocation(PlaceLocation loc) async {
    setState(() {
      _location = loc;
      _loading = true;
      _error = null;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sg_selected_loc', jsonEncode(loc.toJson()));
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    final gen = ++_refreshGen;
    if (mounted) {
      setState(() {
        _loading = _weather == null;
        _error = null;
      });
    }

    // Show cached weather immediately if available
    if (_weather == null) {
      final cached = await _api.loadCachedWeather(_location.lat, _location.lon);
      if (cached != null && mounted) {
        setState(() {
          _weather = cached;
          _loading = false;
        });
      }
    }

    final lat = _location.lat;
    final lon = _location.lon;
    final region = _location.region;
    // Each section loads independently: one failing endpoint (e.g. hospitals)
    // must not block alerts/agri, and stale results for an old location must
    // not overwrite a newer selection.
    final weatherFuture = _api.fetchWeather(lat, lon);
    final alertsFuture = _api.fetchAlerts(lat, lon, region);
    final hospitalsFuture = _api.fetchNearestHospitals(lat, lon);
    final agriFuture = _api.fetchAgri(lat, lon);

    try {
      final w = await weatherFuture;
      if (mounted && gen == _refreshGen) {
        setState(() {
          _weather = w;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted && gen == _refreshGen) {
        setState(() {
          _loading = false;
          if (_weather == null) {
            _error = e.toString().replaceFirst('Exception: ', '');
          }
        });
      }
    }

    AlertsBundle? al;
    var hosp = _hospitals;
    AgriBundle? ag;
    try { al = await alertsFuture; } catch (_) {}
    try { hosp = await hospitalsFuture; } catch (_) {}
    try { ag = await agriFuture; } catch (_) {}
    if (mounted && gen == _refreshGen) {
      setState(() {
        if (al != null) _alerts = al;
        _hospitals = hosp;
        if (ag != null) _agri = ag;
      });
    }
  }

  Future<void> _useGpsLocation() async {
    _snack(_isMy ? 'GPS တည်နေရာ ရှာဖွေနေသည်...' : 'Finding GPS location...');
    final coords = await NativeBridge.getCurrentLocation();
    if (coords == null) {
      _snack(_isMy
          ? 'GPS ဖွင့်ထားပြီး တည်နေရာခွင့်ပြုချက် ပေးထားကြောင်း စစ်ဆေးပါ။'
          : 'Unable to read GPS location. Check location permission.');
      return;
    }
    await _selectLocation(
      PlaceLocation(
        name: _isMy ? 'လက်ရှိတည်နေရာ' : 'My Location',
        region: '',
        regionMy: '${coords['lat']!.toStringAsFixed(2)}, ${coords['lon']!.toStringAsFixed(2)}',
        lat: coords['lat']!,
        lon: coords['lon']!,
      ),
    );
  }

  Future<void> _openLocationPicker() async {
    final controller = TextEditingController();
    List<PlaceLocation> results = PlaceLocation.presetCities;
    bool searching = false;
    var searchSeq = 0;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFF4F8F5),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> runSearch(String q) async {
              final seq = ++searchSeq;
              setSheetState(() => searching = true);
              final found = await _api.searchMyanmarPlaces(q);
              if (!ctx.mounted || seq != searchSeq) return;
              setSheetState(() {
                results = found;
                searching = false;
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.72,
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isMy ? 'မြို့နယ် / ကျေးရွာ ရွေးရန်' : 'Select Myanmar Place',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _useGpsLocation();
                          },
                          icon: const Icon(Icons.my_location, size: 16),
                          label: const Text('GPS'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: controller,
                      textInputAction: TextInputAction.search,
                      onSubmitted: runSearch,
                      decoration: InputDecoration(
                        hintText: _isMy
                            ? 'မြို့နယ်အမည် ရိုက်ရှာပါ (ဥပမာ - ပုသိမ်, မိုးကုတ်)...'
                            : 'Search 56,000+ Myanmar towns...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: () => runSearch(controller.text),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (searching)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          itemCount: results.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (ctx, i) {
                            final p = results[i];
                            return Card(
                              elevation: 0,
                              color: Colors.white,
                              child: ListTile(
                                leading: const Icon(
                                  Icons.location_on_outlined,
                                  color: Color(0xFF0D5C2E),
                                ),
                                title: Text(
                                  p.displayName(_isMy),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(p.displayRegion(_isMy)),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _selectLocation(p);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    controller.dispose();
  }

  Future<void> _shareSummary() async {
    final w = _weather;
    if (w == null) return;
    final codeInfo = WeatherCodeInfo.fromCode(w.current.weatherCode);
    final msg = _isMy
        ? 'မှီခိုရာ — ${_location.displayName(true)}\n'
            '${codeInfo.emoji} ${w.current.tempC.round()}°C (${codeInfo.my})\n'
            'ခံစားရအပူချိန်: ${w.current.feelsLikeC.round()}°C | စိုထိုင်းဆ: ${w.current.humidity}%\n'
            'https://safeguard-myanmar.vercel.app/'
        : 'SafeGuard Myanmar — ${_location.displayName(false)}\n'
            '${codeInfo.emoji} ${w.current.tempC.round()}°C (${codeInfo.en})\n'
            'Feels like: ${w.current.feelsLikeC.round()}°C | Humidity: ${w.current.humidity}%\n'
            'https://safeguard-myanmar.vercel.app/';
    await NativeBridge.shareText(msg);
  }

  Future<void> _checkUpdates({bool silent = false}) async {
    final info = await _api.checkForUpdate();
    if (!mounted) return;
    if (info != null) {
      setState(() => _update = info);
      if (!silent) _showUpdateDialog(info);
    } else if (!silent) {
      _snack(
        _isMy
            ? 'နောက်ဆုံး Version (v${SafeGuardApiService.currentVersion}) ကို သုံးနေပါပြီ။'
            : 'Already on latest version (v${SafeGuardApiService.currentVersion}).',
      );
    }
  }

  void _showUpdateDialog(AppUpdateInfo info) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update အသစ် (v${info.latestVersion})'),
        content: SingleChildScrollView(child: Text(info.notes)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isMy ? 'နောက်မှ' : 'Later'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              NativeBridge.openUrl(info.downloadUrl);
            },
            child: const Text('Download APK'),
          ),
        ],
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: InkWell(
          onTap: _openLocationPicker,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, size: 19, color: Color(0xFF0D5C2E)),
              const SizedBox(width: 4),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _location.displayName(_isMy),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF11261A),
                      ),
                    ),
                    if (_location.displayRegion(_isMy).isNotEmpty)
                      Text(
                        _location.displayRegion(_isMy),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF4A6355),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.keyboard_arrow_down, size: 18),
            ],
          ),
        ),
        actions: [
          if (_update != null)
            IconButton(
              tooltip: 'Update',
              onPressed: () => _showUpdateDialog(_update!),
              icon: const Icon(Icons.system_update, color: Color(0xFF0D5C2E)),
            ),
          IconButton(
            tooltip: _isMy ? 'မျှဝေရန်' : 'Share',
            onPressed: _shareSummary,
            icon: const Icon(Icons.share_outlined, size: 20),
          ),
          TextButton(
            onPressed: () async {
              setState(() => _isMy = !_isMy);
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('sg_lang', _isMy ? 'my' : 'en');
            },
            child: Text(
              _isMy ? 'EN' : 'မြန်မာ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading && _weather == null
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _weather == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off, size: 44, color: Colors.black45),
                          const SizedBox(height: 12),
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed: _refreshAll,
                            child: Text(_isMy ? 'ပြန်စမ်းမည်' : 'Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshAll,
                    child: IndexedStack(
                      index: _tab,
                      children: [
                        TodayTab(
                          location: _location,
                          weather: _weather,
                          alerts: _alerts,
                          isMy: _isMy,
                          onOpenAlerts: () => setState(() => _tab = 2),
                        ),
                        ForecastTab(weather: _weather, isMy: _isMy),
                        AlertsTab(alerts: _alerts, isMy: _isMy),
                        AgriTab(weather: _weather, agri: _agri, isMy: _isMy),
                        HospitalsTab(
                          hospitals: _hospitals,
                          isMy: _isMy,
                          onCheckUpdate: () => _checkUpdates(silent: false),
                        ),
                      ],
                    ),
                  ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.wb_sunny_outlined),
            selectedIcon: const Icon(Icons.wb_sunny),
            label: _isMy ? 'ယနေ့' : 'Today',
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: _isMy ? '၇ ရက်' : '7-Day',
          ),
          NavigationDestination(
            icon: const Icon(Icons.warning_amber_outlined),
            selectedIcon: const Icon(Icons.warning_amber),
            label: _isMy ? 'သတိပေး' : 'Alerts',
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: const Icon(Icons.eco),
            label: _isMy ? 'စိုက်ပျိုး' : 'Farm',
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_hospital_outlined),
            selectedIcon: const Icon(Icons.local_hospital),
            label: _isMy ? 'ဆေးရုံ' : 'Hospitals',
          ),
        ],
      ),
    );
  }
}
