# မှီခိုရာ — SafeGuard Myanmar (Native Flutter Android)

Native Material 3 Flutter Android app powered by the [SafeGuard Myanmar](https://safeguard-myanmar.vercel.app/) backend API.

**Latest release: v2.0.1** — [download the APK](https://github.com/han090-cs/safeguard-myanmar-android/releases/download/v2.0.1/SafeGuard-Myanmar-v2.0.1.apk) (50,899,379 bytes) or see the [v2.0.1 release notes](https://github.com/han090-cs/safeguard-myanmar-android/releases/tag/v2.0.1).

## Highlights

- Material 3 day-mode UI with Android 15 SafeArea handling and a flush NavigationBar
- Location selector searching 56,000+ MIMU Myanmar towns and villages, plus native GPS
- 5 native tabs: Today (hero card, 24h strip, AQI/UV/pressure/visibility, health tips), 7-Day Forecast, Alerts (DMH, 3-day model outlook, USGS/GDACS, GloFAS river, offline 191/192/199 dialer), Farm, and Hospitals + official sources
- Offline weather caching with Open-Meteo fallback
- Automated universal APK build published to GitHub Releases

## Leaf photo check

The Farm tab's leaf-check button opens the SafeGuard Myanmar website Lab (`https://safeguard-myanmar.vercel.app/#lab`) in the browser; there is no native offline leaf photo check in the Android app yet. On the website, rice, potato and cucurbit photos are read on the device. Results are "most likely possibilities" only: below 0.70 confidence the check abstains, and it does not give pesticide names or doses.

## Safety note

Model-based signals in the app are not official emergency warnings. For urgent safety decisions, follow the latest instructions from the relevant authorities.

## Version

`pubspec.yaml` version `2.0.1+5`. v2.0.1 is a bug-fix release over v2.0.0 — see the release notes for the eight fixes.
