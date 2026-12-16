# Ìran: family tree, memories and heritage

<p align="center"><img src="assets/icon/icon.png" width="96" alt="Ìran logo"></p>

**Ìran** (Yorùbá: *lineage, generation*) helps a family build its tree together and keep what usually gets lost: who came from where, the stories behind the names, old photos and voice notes, birthdays and remembrance days. It runs on Android, iOS and the web, built with Flutter on a Spring Boot API.

It started with a school assignment: my nephew was asked to draw his family tree and write his family's story, and most of the answers lived in a few elders' memories. Ìran is my attempt to give those answers a home that the whole family can add to.

**Try it:** [web app](https://iran-5528a.web.app) · [Android APK](https://drive.google.com/file/d/1N9QNhfidBXuv8vXS5zj4bGv6V19FBRse/view?usp=drive_link) (Android 7+) · [demo video](https://drive.google.com/file/d/1qTV96-oz1rje0RAaO-vYhIKKT13AsuTb/view?usp=drive_link). Use the demo family on the sign-in screen to look around.

<table>
<tr>
<td><img src="docs/screenshots/02-family-tree.png" alt="Family tree with a person's details"></td>
<td><img src="docs/screenshots/03-life-timeline.png" alt="A person's life timeline"></td>
</tr>
<tr>
<td align="center">The family tree: tap anyone for their story, relatives and memories</td>
<td align="center">A life timeline, built from the tree and shared memories</td>
</tr>
<tr>
<td><img src="docs/screenshots/08-migration-map.png" alt="Migration map"></td>
<td><img src="docs/screenshots/06-calendar.png" alt="Family calendar"></td>
</tr>
<tr>
<td align="center">How the family spread, from hometown to where everyone lives now</td>
<td align="center">Birthdays, anniversaries, remembrance days and family events</td>
</tr>
<tr>
<td><img src="docs/screenshots/05-memories.png" alt="Memories by generation"></td>
<td><img src="docs/screenshots/04-health-privacy.png" alt="Family health history"></td>
</tr>
<tr>
<td align="center">Memories with photos, video and voice notes, grouped by generation</td>
<td align="center">Health history, with privacy chosen for each record</td>
</tr>
</table>

More screenshots: [`docs/screenshots`](docs/screenshots).

This repository is the Flutter app. The API is a separate Spring Boot project (`iran-backend`), live at `https://iran-9y74.onrender.com`.

---

## Features

| Area | What it does |
| --- | --- |
| **Family tree** | Figma-style zoom and pan; tap anyone for details. Couples sit side by side and children are centred below. Search ignores tone marks ("abeokuta" finds Abẹ́òkúta). Filters: generation, living or deceased, sex, my direct line. |
| **Real family structures** | Several wives, each with her own branch of children, in marriage order. Divorce, separation and widowhood (tap the pencil on a spouse), remarriage, step-families, and birth, adoptive or foster parents; an adopted child keeps both families. Divorces and adoptions are drawn dashed, with a legend. |
| **Join and claim** | Join with an invite code, then tap your card and choose **This is me**. Admins invite relatives with a role, optionally linked to their existing profile. |
| **Person page** | Profile plus a **life timeline**: born, married, children and grandchildren, losses, and every memory about them. Two columns on wide screens, tabs on phones. |
| **Relationship words** | "Your ẹ̀gbọ́n", "ابن خال", "nwadiana", "orogún", "former stepmother", "adoptive father": the right word for elder/younger, father's/mother's side, co-wives, step and half relatives, and more. Families can edit any word. |
| **Memories** | Photos, **videos** (up to 3 minutes) and **voice notes** recorded in the app (up to 5 minutes), tagged to people, a generation or the whole family. |
| **Health history** | Conditions, allergies, genotype and blood group. Each record is *only me*, *close family* or *whole family*. "Runs in the family" patterns and sickle-cell odds for couples. Needs explicit consent. |
| **Calendar and reminders** | Birthdays, anniversaries, remembrance days and events with RSVP, plus push reminders (Firebase). |
| **Migration map** | Roots → born → lives now for everyone, as arcs coloured by generation. Press ▶ to watch the family spread. |
| **Remembrance and oríkì** | On a departed relative's profile, the family lights candles and writes tributes. Oríkì (praise poetry) on any profile, and in the family book. |
| **Family dues** | Levies for reunions, burials or projects: amount each, due date, who pays. The treasurer records transfers and cash (part payments too); everyone sees progress, and who-paid-what is visible to all or to admins only. |
| **Email** | Optional email reminders and a weekly family digest, with one-tap unsubscribe. |
| **Family book** | A printable book made on the phone: cover, the family's story, the tree, a part per generation with a chapter for each person (their story, *a life in moments*, memories with photos), a map of the family's journeys, *In loving memory*, and a notes page. A4 or A5 booklet; dates of living relatives can be left out. |
| **Import, export, print** | GEDCOM import (with a preview) and export, and a printable tree PDF (A4 to A2, or a multi-page poster). |
| **English, French and Arabic** | Pick the app language in Settings (or follow the phone). Arabic switches the whole layout to right to left; dates, times and plurals follow the language. |
| **Offline and data saver** | No signal? The tree, memories, calendar, map and dues you last opened stay readable, with an offline banner (health records are never saved on the phone). Data saver asks for smaller, more compressed photos. |
| **Onboarding** | A welcome guide for new accounts, a spotlight tour of the tree, and searchable Help & FAQs. |
| **Privacy and legal** | Terms & Privacy acceptance at sign-up (and again whenever they change), separate health-data consent, light/dark themes. |

## Tech stack

| Concern | Choice |
| --- | --- |
| UI | Flutter 3 / Material 3, one codebase for Android, iOS and web |
| State | Riverpod 2 (`FutureProvider.family`, `autoDispose`, `AsyncNotifier` for auth) |
| HTTP | Dio with a queued interceptor (one token refresh for many 401s) |
| Secure storage | `flutter_secure_storage` (Keychain / Keystore) |
| Media | `image_picker`, `record`, `video_player`, `just_audio`; direct, signed uploads to Cloudinary |
| Maps | `flutter_map` + OpenStreetMap tiles (no API key) |
| PDF | `pdf` + `printing` |
| Push | `firebase_messaging` |
| Files | `file_picker`, `share_plus` (GEDCOM) |

## Getting started

**You need:** Flutter 3.35 or newer (stable) and Dart 3.5 or newer. For mobile, also Android Studio or Xcode.

This repository holds the Dart code, assets and tests. Let Flutter create the platform folders, then copy the code in:

```bash
flutter create --org com.iran --platforms android,ios,web iran_app_new
# copy pubspec.yaml, analysis_options.yaml, assets/, lib/ and test/ into iran_app_new/
# (replace the generated lib/main.dart and test/widget_test.dart)
cd iran_app_new
flutter pub get
flutter analyze
flutter test
```

Then the one-time setup: platform permissions, the Firebase config, and icons and splash (all below).

### Run

```bash
flutter run -d chrome --web-port 5000     # web (port 5000 is allowed by the API's CORS settings)
flutter run                                # phone or emulator
```

Tap **Use the demo family** on the login screen (`demo@iran.app` / `Ogunleye2026!`). The free server sleeps after 15 minutes of no traffic, so the first request can take about a minute; the app shows "Waking up the server…" meanwhile.

### Configuration (`--dart-define`)

| Name | Default | Use |
| --- | --- | --- |
| `API_URL` | `https://iran-9y74.onrender.com` | Your local API: `http://localhost:8080` (web, iOS simulator) or `http://10.0.2.2:8080` (Android emulator) |
| `FCM_VAPID_KEY` | empty | Web push only (Firebase Web Push certificate key) |
| `MAP_TILES` | OpenStreetMap | A tile URL template from a keyed provider (MapTiler, Stadia) if traffic grows |

## Platform setup (once)

**Android**: in `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- above <application> -->
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<queries>
    <intent><action android:name="android.intent.action.DIAL" /><data android:scheme="tel" /></intent>
    <intent><action android:name="android.intent.action.VIEW" /><data android:scheme="https" /></intent>
</queries>

<!-- inside <application>: white notification icon (copy assets/icon/android-notification/* into res/) -->
<meta-data android:name="com.google.firebase.messaging.default_notification_icon"
           android:resource="@drawable/ic_notification" />
```

**iOS**: in `ios/Runner/Info.plist`, add `NSPhotoLibraryUsageDescription`, `NSCameraUsageDescription` and `NSMicrophoneUsageDescription`. Each value is a short reason, e.g. "Record voice notes for family memories". In Xcode, add the *Push Notifications* and *Background Modes → Remote notifications* capabilities.

**macOS**: add `com.apple.security.network.client` (used for PDF fonts and map tiles) and `com.apple.security.device.audio-input` to both entitlements files.

**Web**: the browser asks for the microphone on first use. Recording only works on HTTPS or localhost.

### Push notifications (Firebase)

1. Connect the app to your Firebase project with `dart pub global activate flutterfire_cli`, then `flutterfire configure --project=<id>`. This writes `lib/firebase_options.dart`.
2. iOS: upload an APNs key in the Firebase console. Web (optional): run with `--dart-define=FCM_VAPID_KEY=<key>`.
3. Set `FCM_SERVICE_ACCOUNT` on the API, then use *Settings → Reminders → Send me a test notification*.

Without Firebase the app still works; reminders appear in the in-app inbox.

### App icon and launch screen

```bash
dart run flutter_launcher_icons        # Android (adaptive and themed), iOS, web, Windows, macOS
dart run flutter_native_splash:create  # native launch screen, light and dark
```

The source art is in `assets/icon/`, and `make_icons.py` redraws it.

## Project structure

```
lib/
├── main.dart                  splash → login → Terms gate → families
├── core/                      API client, token store, config, theme, logo, splash, push, spotlight tour
├── data/                      models.dart (JSON ↔ Dart), iran_api.dart (one method per endpoint),
│                              providers.dart (Riverpod), uploader.dart (pick → preview → upload)
└── features/
    ├── auth/                  login and sign-up (with the Terms & Privacy checkbox)
    ├── legal/                 Privacy Policy / Terms screens, acceptance gate, health consent
    ├── families/              family list and dashboard, family home (tabs or side rail), invites, GEDCOM
    ├── tree/                  layout algorithm, canvas, search and filters, details, form, print
    ├── dues/                  dues list, detail with payments, form, rules (money in minor units)
    ├── remembrance/           candles and tributes on a departed relative's profile
    ├── (l10n at lib/l10n)     ARB files for English, French, Arabic + language setting
    ├── book/                  family book: plan (who, order, memories, map projection) and PDF pages
    ├── person/                full person page and life timeline
    ├── memories/              feed, add memory, voice recorder, audio and video players
    ├── calendar/              agenda, events, RSVP
    ├── map/                   migration map and arcs
    ├── health/                health history and records
    ├── kinship/               relationship-word language and family word editor
    ├── notifications/         inbox and reminder settings
    └── settings/              settings and Help & FAQs
```

## Testing

```bash
flutter test
```

| Test | What it checks |
| --- | --- |
| `tree_layout_test` | No overlapping cards; couples side by side; children under parents |
| `tree_filter_test` | Accent-free search, maiden names, filter combinations, direct line |
| `life_events_test` | Timeline order, events after death left out, age at an event |
| `arcs_test` | Arcs start and end on the places; opposite moves don't overlap; map JSON parses |
| `spotlight_tour_test` | Steps, skipping missing targets, Back, the Esc key |
| `widget_test` | Login screen, sign-up needs the Terms box, legal links |
| `simple_markdown_test` | Legal document rendering |
| `health_models_test`, `kinship_model_test`, `picked_media_test` | JSON parsing and media kinds |

## Privacy and legal

- **Sign-up:** the "I'm 18 or older… and I agree to the Terms of Use and Privacy Policy" box must be ticked; the server refuses sign-up without it and records which version was accepted.
- **New versions:** when the documents change (the server's `LegalDocs.VERSION`), every user sees *Accept and continue* after their next login.
- **Health data:** health information is sensitive personal data under the Nigeria Data Protection Act 2023. The app asks for explicit consent before the first health record, and the consent can be withdrawn in *Settings → Privacy & legal*.
- **Deleting an account:** *Settings → Delete my account* explains what is deleted and what stays, then asks for the password and the word DELETE. Google Play's "Delete account URL" is `https://<api-host>/legal/delete-account`.
- **Where the text lives:** the documents are served by the API (in-app, and as web pages at `/legal/privacy` and `/legal/terms` for the app stores).

**They are drafts for review by a lawyer.** Complete every item in [brackets] before launch.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `The method 'decodeLazy' isn't defined for the type 'ZLibDecoder'` | `pubspec.yaml` overrides `archive` to 4.5+; run `flutter pub upgrade`, then `flutter clean` |
| Map tiles say "API KEY REQUIRED" | Old build using CARTO tiles. Current builds use OpenStreetMap in both themes (dark mode is a filter); rebuild |
| "A RenderFlex overflowed" in a bottom sheet | Long sheets must use `isScrollControlled: true` plus a scroll view (the language picker is fixed) |
| Voice notes fail on Android | Add `RECORD_AUDIO` to the manifest (above) |
| First request is slow | The free server is waking up; wait about a minute |
| `flutter pub get` version errors | `flutter pub upgrade --major-versions` |

## Demo builds: web and APK

`./scripts/build_demo.sh` runs the tests, builds the web app into `build/web/` and an Android APK into `dist/iran-<version>.apk`. Add `DEPLOY=1` to also publish the web app to Firebase Hosting (project `iran-5528a`, config in `firebase.json`), at `https://iran-5528a.web.app`. The backend must allow that origin: `CORS_ORIGINS` on Render.

The APK is signed with the debug key, which is fine to install from a link or Google Drive but **not** accepted by Google Play; Play builds need your own upload keystore (see the production plan).

## Offline mode

`core/offline.dart`: a Dio interceptor saves each good `GET` answer for the main screens and, when the network is unreachable (not when the server answers with an error), serves the saved copy and flips `OfflineCache.online`, which shows the banner. Paged results after the first page and health records are never saved. Saved data has a 3 MB budget (oldest dropped first) and is cleared on logout, session expiry and account deletion, so the next person on a shared phone sees nothing. Writes aren't queued: they fail with "You're offline…" rather than syncing later, which keeps conflicts out of a family tree.

`core/data_saver.dart`: rewrites Cloudinary delivery URLs to `f_auto,q_auto:eco,w_<size>` so the CDN sends WebP/AVIF at the size actually shown (normal mode uses `q_auto` at 2× for sharp screens).

## Translations

Strings live in `lib/l10n/app_en.arb` (the template), `app_fr.arb` and `app_ar.arb`. `flutter pub get` regenerates `lib/l10n/app_localizations.dart` (see `l10n.yaml`); screens use `context.l10n.someKey`.

- **Placeholders and plurals** use ICU syntax: `"{count, plural, =1{1 day before} other{{count} days before}}"`. Arabic has six plural forms; the files use `=1`, `=2`, `few` (3–10) and `other` (11+), so "بعد يومين" and "بعد 11 يومًا" are both right.
- **Right to left:** Arabic flips rows, padding and icons automatically. Anything that must sit at the *start* uses `EdgeInsetsDirectional`, `BorderDirectional`, `PositionedDirectional` and `AlignmentDirectional`, never `left`. The tree itself keeps its left-to-right layout, like a printed chart.
- **Fonts:** Inter and Plus Jakarta Sans have no Arabic letters, so the theme falls back to Noto Sans Arabic (needed on the web; phones have a system Arabic font).
- **Dates** use `intl` with the app's language (`Intl.defaultLocale` is kept in step in `MaterialApp.builder`).
- To add a language: copy `app_en.arb` to `app_xx.arb`, translate the values, and add it to `appLanguages` in `lib/l10n/l10n.dart`. `build/untranslated.json` lists anything missing.

## Roadmap

- [ ] Translate the remaining screens (health history, GEDCOM, print options), help articles and the printed book
- [ ] Calendar titles from the server ("Tolu turns 36") still come in English: send structured fields and word them in the app

---

© [year] [Legal name of operator]. All rights reserved.
