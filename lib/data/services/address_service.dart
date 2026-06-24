import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/address_model.dart';
import '../network/api_endpoints.dart';
import '../network/api_exception.dart';
import '../network/network_service.dart';

/// Manages CRUD operations for a user's saved delivery addresses.
///
/// Inject via [addressServiceProvider]:
/// ```dart
/// final service = ref.read(addressServiceProvider);
/// final addresses = await service.getAddresses();
/// ```
class AddressService {
  const AddressService(this._dio);

  final Dio _dio;

  // ──────────────────────────────────────────────
  // Read
  // ──────────────────────────────────────────────

  /// Returns all saved addresses for the authenticated user.
  Future<List<AddressModel>> getAddresses() async {
    try {
      final response = await _dio.get(ApiEndpoints.addresses);

      final rawList = _extractList(response.data);
      return rawList
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to load addresses: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Create
  // ──────────────────────────────────────────────

  /// Saves a new delivery address.
  ///
  /// Returns the server-created [AddressModel] (with a server-assigned `id`).
  Future<AddressModel> addAddress(AddressModel address) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.addresses,
        data: address.toJson()..remove('id'), // Let the server assign the ID.
      );

      final data = response.data as Map<String, dynamic>;
      return AddressModel.fromJson(
          data['address'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to add address: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Update
  // ──────────────────────────────────────────────

  /// Updates an existing address by [id].
  Future<AddressModel> updateAddress(AddressModel address) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.addressById(address.id),
        data: address.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      return AddressModel.fromJson(
          data['address'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to update address: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Delete
  // ──────────────────────────────────────────────

  /// Permanently deletes the address with the given [id].
  Future<void> deleteAddress(String id) async {
    try {
      await _dio.delete(ApiEndpoints.addressById(id));
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to delete address: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Set default
  // ──────────────────────────────────────────────

  /// Marks the address with [id] as the user's default delivery address.
  Future<void> setDefaultAddress(String id) async {
    try {
      await _dio.patch(
        '${ApiEndpoints.addressById(id)}/default',
      );
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to set default address: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Private helpers
  // ──────────────────────────────────────────────

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final value = data['addresses'] ?? data['data'];
      if (value is List) return value;
    }
    return [];
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Riverpod provider
// ──────────────────────────────────────────────────────────────────────────────

/// Provides [AddressService] with the shared [NetworkService] injected.
final addressServiceProvider = Provider<AddressService>((ref) {
  return AddressService(NetworkService.instance.dio);
});
