import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/branch_model.dart';
import '../models/food_item_model.dart';
import '../network/api_endpoints.dart';
import '../network/api_exception.dart';
import '../network/network_service.dart';

/// Handles all food-menu and branch-listing HTTP calls.
///
/// Inject via [foodServiceProvider]:
/// ```dart
/// final service = ref.read(foodServiceProvider);
/// final branches = await service.getBranches();
/// ```
class FoodService {
  const FoodService(this._dio);

  final Dio _dio;

  // ──────────────────────────────────────────────
  // Branches
  // ──────────────────────────────────────────────

  /// Returns all available Fuoco branches.
  Future<List<BranchModel>> getBranches() async {
    try {
      final response = await _dio.get(ApiEndpoints.branches);

      final rawList = _extractList(response.data, 'branches');
      return rawList
          .map((e) => BranchModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to load branches: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Menu / Food Items
  // ──────────────────────────────────────────────

  /// Returns menu items, optionally filtered by [category] or a search [query].
  ///
  /// Both parameters are optional — passing `null` returns all items.
  Future<List<FoodItemModel>> getMenu({
    String? category,
    String? query,
    String? branchId,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.menu,
        queryParameters: {
          if (category != null && category.isNotEmpty) 'category': category,
          if (query != null && query.isNotEmpty) 'search': query,
          if (branchId != null && branchId.isNotEmpty) 'branchId': branchId,
          'page': page,
          'limit': limit,
        },
      );

      final rawList = _extractList(response.data, 'items');
      return rawList
          .map((e) => FoodItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to load menu: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Categories
  // ──────────────────────────────────────────────

  /// Returns the list of available menu category slugs.
  ///
  /// Example response: `["burger", "pizza", "appetizers", "combo"]`
  Future<List<String>> getCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.categories);

      final rawList = _extractList(response.data, 'categories');
      return rawList.map((e) => e.toString()).toList();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to load categories: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Featured Banners
  // ──────────────────────────────────────────────

  /// Returns a list of banner image URLs for the home-screen carousel.
  ///
  /// Each map contains at least `imageUrl` and optionally `link`, `title`.
  Future<List<Map<String, dynamic>>> getFeaturedBanners() async {
    try {
      final response = await _dio.get(ApiEndpoints.featuredBanners);

      final rawList = _extractList(response.data, 'banners');
      return rawList
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to load banners: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Private helpers
  // ──────────────────────────────────────────────

  /// Safely extracts a list from various API response shapes:
  /// - `{ "items": [...] }` → uses the [key] value
  /// - `[...]`              → returns directly
  List<dynamic> _extractList(dynamic data, String key) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final value = data[key] ?? data['data'];
      if (value is List) return value;
    }
    return [];
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Riverpod provider
// ──────────────────────────────────────────────────────────────────────────────

/// Provides [FoodService] with the shared [NetworkService] injected.
final foodServiceProvider = Provider<FoodService>((ref) {
  return FoodService(NetworkService.instance.dio);
});
