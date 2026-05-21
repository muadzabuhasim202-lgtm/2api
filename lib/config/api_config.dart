import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get unsplashAccessKey {
    return dotenv.env['UNSPLASH_ACCESS_KEY'] ?? '';
  }

  static bool get hasUnsplashKey {
    return unsplashAccessKey.isNotEmpty &&
        unsplashAccessKey != 'YOUR_UNSPLASH_ACCESS_KEY_HERE';
  }
}
