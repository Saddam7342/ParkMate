# Publishing ParkMate to the Google Play Store

End-to-end guide: signing → build → upload. Commands are Windows
PowerShell-friendly. Package id is already `com.parkmate.parkmate`.

---

## 0. One-time prerequisites
- A Google Play Developer account ($25 one-time) → https://play.google.com/console
- A privacy policy URL hosted somewhere public (required by Play).
- `flutter doctor` clean for Android.

---

## 1. Create your upload keystore (once, keep it forever)

> If you lose this key you can't update the app (unless you enrolled in
> Play App Signing, which is the default and recommended — see §6). Back
> it up somewhere safe and private.

```powershell
keytool -genkey -v `
  -keystore $env:USERPROFILE\parkmate-upload.jks `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias upload
```
It will ask for a password and your name/org. Remember the password.

### Create `android/key.properties` (already git-ignored)
```properties
storePassword=YOUR_STORE_PASSWORD TCP/IP.123
keyPassword=YOUR_KEY_PASSWORD TCP/IP.123
keyAlias=upload
storeFile=C:/Users/YOUR_USER/parkmate-upload.jks
```
- Use forward slashes in `storeFile`.
- **Never commit this file or the .jks** — `android/.gitignore` already
  excludes `key.properties`, `*.jks`, `*.keystore`.

The Gradle signing config is already wired in
`android/app/build.gradle.kts`: it uses this key when `key.properties`
exists, and falls back to debug signing otherwise (so dev still works).

---

## 2. Set the version

Play requires a **higher `versionCode` on every upload**. It's derived
from `pubspec.yaml`:

```yaml
version: 1.0.0+1     # versionName=1.0.0, versionCode=1
```
Bump the part after `+` for each release (e.g. `1.0.1+2`, `1.1.0+3`).

---

## 3. Build the release bundle (AAB — required by Play)

```powershell
flutter clean
flutter pub get
flutter build appbundle --release
```
Output: `build\app\outputs\bundle\release\app-release.aab`

Verify it's signed with your upload key (not debug):
```powershell
# Optional sanity check
flutter build appbundle --release --verbose | Select-String "Signing"
```

(For local testing on a device you can also build an APK:
`flutter build apk --release`, then `adb install -r build\app\outputs\flutter-apk\app-release.apk`.)

---

## 4. Pre-upload checklist (avoid Play rejections)

ParkMate declares these permissions — the Play Console will ask you to
justify the sensitive ones during the release form:

| Permission | Play Console requirement |
|---|---|
| `ACCESS_FINE_LOCATION` | **Location declaration** — explain it's for saving/finding the parked spot. Foreground only (you don't use background location). |
| `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` | **Exact alarm declaration** — used for the parking-expiry reminder. Justify, or switch to inexact alarms to skip it. |
| `POST_NOTIFICATIONS` | No declaration; just runtime-requested. |
| `RECEIVE_BOOT_COMPLETED` | Standard for rescheduling notifications. |

Also confirm in `android/app/build.gradle.kts` that `targetSdk` meets
Play's current minimum (Play enforces a recent target each year; Flutter's
default usually satisfies it — bump `targetSdk` explicitly if Play warns).

Data safety form: ParkMate stores parking locations **on-device only**
(Hive) and sends nothing to a server → declare "no data collected/shared"
unless you add analytics later.

---

## 5. Store listing assets you must prepare

| Asset | Spec |
|---|---|
| App icon | 512×512 PNG, 32-bit, no transparency. Use `assets/brand/app_icon_master.png` (already 1024² — downscale to 512). |
| Feature graphic | 1024×500 PNG/JPG. |
| Phone screenshots | 2–8 images, PNG/JPG, 16:9 or 9:16, each side 320–3840px. (See the captured set in `store/screenshots/`.) |
| Short description | ≤80 chars. |
| Full description | ≤4000 chars. |
| Privacy policy | Public URL. |

Suggested copy:
- **Short:** "Never lose your car again. One tap to save your spot, a live compass to walk back."
- **Title:** ParkMate

---

## 6. Upload via Play Console

1. **Play Console → Create app** → name "ParkMate", app/free, declarations.
2. Keep **Play App Signing** enabled (default) — Google holds the real app
   signing key; your `.jks` is just the *upload* key. This is the safety
   net if you ever lose the upload key.
3. **Testing → Internal testing → Create release** → upload
   `app-release.aab` → add release notes → roll out to internal testers
   (add your own email as a tester).
4. Install via the opt-in link, smoke-test on real devices.
5. Complete **all** the left-nav tasks (store listing, content rating,
   data safety, target audience, ads, privacy policy).
6. Promote the release: Internal → Closed (optional) → **Production**.
7. First production submission goes through Google review (hours–days).

---

## 7. Shipping updates later
```powershell
# 1. bump version in pubspec.yaml (e.g. 1.0.1+2)
# 2. rebuild and upload the new AAB
flutter build appbundle --release
# 3. Play Console → Production → Create release → upload → roll out
```

---

## Command cheat-sheet
```powershell
keytool -genkey -v -keystore $env:USERPROFILE\parkmate-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
# (create android/key.properties)
flutter clean; flutter pub get
flutter build appbundle --release        # → build/app/outputs/bundle/release/app-release.aab
# upload the .aab in Play Console
```

---

## 8. Windows build troubleshooting

**Kotlin daemon crash / "different roots" on `flutter build appbundle`.**
If the project and the Dart pub cache live on different drives (project on
`D:`, pub cache under `C:\Users\...\AppData\Local\Pub\Cache`), Kotlin's
*incremental* compiler can't relativize the cross-drive paths and crashes —
Flutter then reports it as "failed to strip debug symbols." Already fixed
here via `kotlin.incremental=false` in `android/gradle.properties`. If it
ever recurs, also run `flutter clean` to clear stale caches.

**"failed to strip debug symbols from native libraries" (non-fatal).**
The `.aab` is still produced and is valid to upload — the native debug
symbols just aren't stripped (slightly larger bundle). Safe to ignore. To
chase the smaller bundle, run `flutter doctor` and resolve any NDK warnings.

