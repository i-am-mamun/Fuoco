import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order_model.dart';
import '../network/api_endpoints.dart';
import '../network/api_exception.dart';
import '../network/network_service.dart';

/// Manages order placement, history retrieval, and order tracking.
///
/// Inject via [orderServiceProvider]:
/// ```dart
/// final service = ref.read(orderServiceProvider);
/// final order = await service.createOrder(newOrder);
/// ```
class OrderService {
  const OrderService(this._dio);

  final Dio _dio;

  // ──────────────────────────────────────────────
  // Place Order
  // ──────────────────────────────────────────────

  /// Submits a new order to the backend.
  ///
  /// Returns the confirmed [OrderModel] with a server-assigned `id` and
  /// initial status.
  Future<OrderModel> createOrder(OrderModel order) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.orders,
        data: order.toJson()..remove('id'), // Server assigns ID.
      );

      final data = response.data as Map<String, dynamic>;
      return OrderModel.fromJson(
          data['order'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to place order: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Order History
  // ──────────────────────────────────────────────

  /// Returns all past orders for the authenticated user, newest first.
  Future<List<OrderModel>> getOrderHistory({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.orders,
        queryParameters: {'page': page, 'limit': limit},
      );

      final rawList = _extractList(response.data);
      return rawList
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to load order history: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Cancel Order
  // ──────────────────────────────────────────────

  /// Requests cancellation of the order with the given [orderId].
  ///
  /// Only orders in `pending` or `confirmed` status can typically be cancelled.
  Future<OrderModel> cancelOrder(String orderId) async {
    try {
      final response = await _dio.patch(
        '${ApiEndpoints.orders}/$orderId/cancel',
      );

      final data = response.data as Map<String, dynamic>;
      return OrderModel.fromJson(
          data['order'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to cancel order: $e');
    }
  }

  // ──────────────────────────────────────────────
  // Order Tracking
  // ──────────────────────────────────────────────

  /// Returns a single [Future] snapshot of the current order status.
  Future<OrderModel> trackOrder(String orderId) async {
    try {
      final response = await _dio.get(ApiEndpoints.ordersTrack(orderId));
      final data = response.data as Map<String, dynamic>;
      return OrderModel.fromJson(
          data['order'] as Map<String, dynamic>? ?? data);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiExceptionMapper.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw UnknownApiException('Failed to track order: $e');
    }
  }

  /// Returns a [Stream] that polls the tracking endpoint every
  /// [pollInterval] seconds, emitting updated [OrderModel]s.
  ///
  /// The stream completes automatically once the order reaches a terminal
  /// state (`delivered` or `cancelled`).
  ///
  /// ### Usage in a Riverpod provider
  /// ```dart
  /// final trackingProvider = StreamProvider.autoDispose.family<OrderModel, String>(
  ///   (ref, orderId) => ref.read(orderServiceProvider).trackOrderStream(orderId),
  /// );
  /// ```
  Stream<OrderModel> trackOrderStream(
    String orderId, {
    Duration pollInterval = const Duration(seconds: 15),
  }) async* {
    while (true) {
      final order = await trackOrder(orderId);
      yield order;

      // Stop polling once the order is in a terminal state.
      if (order.status == OrderStatus.delivered ||
          order.status == OrderStatus.cancelled) {
        return;
      }

      await Future.delayed(pollInterval);
    }
  }

  // ──────────────────────────────────────────────
  // Private helpers
  // ──────────────────────────────────────────────

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final value = data['orders'] ?? data['data'];
      if (value is List) return value;
    }
    return [];
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Riverpod provider
// ──────────────────────────────────────────────────────────────────────────────

/// Provides [OrderService] with the shared [NetworkService] injected.
final orderServiceProvider = Provider<OrderService>((ref) {
  return OrderService(NetworkService.instance.dio);
});

/// A convenience [StreamProvider.family] for live order tracking.
///
/// Auto-disposes when the consumer leaves scope, stopping the polling loop.
final orderTrackingProvider =
    StreamProvider.autoDispose.family<OrderModel, String>((ref, orderId) {
  return ref.read(orderServiceProvider).trackOrderStream(orderId);
});
