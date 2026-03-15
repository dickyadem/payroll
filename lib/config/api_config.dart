class ApiConfig {
  // Change this to your server IP for Android device/emulator
  // For Windows desktop, localhost works fine
  // For Android emulator, use 10.0.2.2 instead of localhost
  static const String baseUrl = 'http://localhost:4000';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const int pageLimit = 10;
}
