# မှီခိုရာ — SafeGuard Myanmar (Android App v1.1)

Lightweight Native Kotlin Android wrapper for [SafeGuard Myanmar](https://safeguard-myanmar.vercel.app/).

## What's in v1.1
- Alert Notification polling (`/api/dmh/alerts` & `/api/hazard-feed`) with Android Notification Channel & permission prompt
- Offline Emergency Quick Dialer on the Offline screen (Fire 191, Ambulance 192, Police 199)
- Optional permanent Keystore signing via GitHub Secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`)
- GPS Location, Camera + Gallery Leaf Check picker, Pull-to-refresh, Smart Offline screen, In-App Update Checker, and Direct GitHub Releases APK
