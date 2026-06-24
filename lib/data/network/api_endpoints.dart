/// Central registry for all API endpoint paths used in the Fuoco app.
///
/// All paths are relative to the [DioClient] base URL.
/// Use [ApiEndpoints.ordersTrack] (which requires an id) as a template method.
class ApiEndpoints {
  // Private constructor — this is a pure-namespace class.
  const ApiEndpoints._();

  // ──────────────────────────────────────────────
  // Auth
  // ──────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/auth/profile';
  static const String refreshToken = '/auth/refresh';

  // ──────────────────────────────────────────────
  // Branches
  // ──────────────────────────────────────────────
  static const String branches = '/branches';

  // ──────────────────────────────────────────────
  // Menu / Food
  // ──────────────────────────────────────────────
  static const String menu = '/menu';
  static const String categories = '/categories';
  static const String featuredBanners = '/banners/featured';

  // ──────────────────────────────────────────────
  // Orders
  // ──────────────────────────────────────────────
  static const String orders = '/orders';

  /// Returns the endpoint to track a specific order.
  /// Example: `/orders/track/abc123`
  static String ordersTrack(String id) => '/orders/track/$id';

  // ──────────────────────────────────────────────
  // Addresses
  // ──────────────────────────────────────────────
  static const String addresses = '/addresses';

  /// Returns the endpoint for a specific address (update / delete).
  static String addressById(String id) => '/addresses/$id';
}
