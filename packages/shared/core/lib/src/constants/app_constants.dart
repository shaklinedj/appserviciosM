class AppConstants {
  // Payment split percentages
  static const double platformPercentage = 0.15; // 15%
  static const double professionalPercentage = 0.85; // 85%

  // Map configuration
  static const double defaultLatitude = 40.4168; // Madrid
  static const double defaultLongitude = -3.7038;
  static const double defaultZoom = 12.0;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Image upload
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];

  // Chat
  static const int maxMessageLength = 1000;
  static const int messagesPerPage = 50;

  // Reviews
  static const int minRating = 1;
  static const int maxRating = 5;
  static const int maxReviewLength = 500;

  // Service distance (km)
  static const double maxServiceDistance = 50.0;
}
