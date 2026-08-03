class AppConstants {
  // App Information
  static const String appName = 'Doctor Care';
  static const String appVersion = '1.0.0';

  // API Configuration (for when backend is connected)
  static const String baseUrl = 'https://api.doctorcare.com/v1';
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000;

  // Available Time Slots for Appointment Booking
  static const List<String> availableTimeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '01:00 PM',
    '02:30 PM',
    '04:00 PM',
    '05:30 PM',
  ];

  // Common Spacing & Dimensions
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 24.0;

  // Storage Keys (GetStorage or SharedPreferences)
  static const String keyToken = 'user_token';
  static const String keyUser = 'user_data';
  static const String keyIsLoggedIn = 'is_logged_in';
}