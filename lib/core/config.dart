/// Where the API lives. Change it without editing code:
///   flutter run --dart-define=API_URL=http://10.0.2.2:8080        (Android emulator → your laptop)
///   flutter run --dart-define=API_URL=http://localhost:8080        (web / iOS simulator → your laptop)
/// With no flag, the app talks to the live server on Render.
class AppConfig {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://iran-9y74.onrender.com',
  );
}
