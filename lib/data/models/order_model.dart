import 'address_model.dart';
import 'food_item_model.dart';

/// Represents a line item inside an [OrderModel].
class OrderItemModel {
  const OrderItemModel({
    required this.foodItem,
    required this.quantity,
    this.specialInstructions,
  });

  final FoodItemModel foodItem;
  final int quantity;

  /// Optional per-item customer note (e.g. "no onions").
  final String? specialInstructions;

  double get subtotal => foodItem.price * quantity;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      foodItem: FoodItemModel.fromJson(
          json['foodItem'] as Map<String, dynamic>? ??
          json['food_item'] as Map<String, dynamic>? ??
          {}),
      quantity: json['quantity'] as int? ?? 1,
      specialInstructions: json['specialInstructions'] as String? ??
          json['special_instructions'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'foodItem': foodItem.toJson(),
        'quantity': quantity,
        if (specialInstructions != null)
          'specialInstructions': specialInstructions,
      };

  OrderItemModel copyWith({
    FoodItemModel? foodItem,
    int? quantity,
    String? specialInstructions,
  }) {
    return OrderItemModel(
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

/// Represents a complete customer order.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.items,
    required this.branchId,
    required this.deliveryAddress,
    required this.totalAmount,
    required this.deliveryFee,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
    this.discountAmount = 0.0,
    this.couponCode,
    this.notes,
  });

  final String id;

  /// Ordered food items with quantities.
  final List<OrderItemModel> items;

  final String branchId;
  final AddressModel deliveryAddress;

  /// Sum of all item subtotals before fees/discounts.
  final double totalAmount;

  final double discountAmount;
  final double deliveryFee;

  final OrderStatus status;

  /// e.g. `"cash"`, `"card"`, `"online"`.
  final String paymentMethod;

  final DateTime createdAt;

  /// Applied coupon/promo code, if any.
  final String? couponCode;

  /// Overall order notes (in addition to per-item instructions).
  final String? notes;

  // Convenience getters
  double get grandTotal => totalAmount - discountAmount + deliveryFee;
  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  // ──────────────────────────────────────────────
  // Serialisation
  // ──────────────────────────────────────────────

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      branchId:
          json['branchId'] as String? ?? json['branch_id'] as String? ?? '',
      deliveryAddress: AddressModel.fromJson(
          json['deliveryAddress'] as Map<String, dynamic>? ??
          json['delivery_address'] as Map<String, dynamic>? ??
          {}),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ??
          (json['total_amount'] as num?)?.toDouble() ??
          0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ??
          (json['discount_amount'] as num?)?.toDouble() ??
          0.0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ??
          (json['delivery_fee'] as num?)?.toDouble() ??
          0.0,
      status: OrderStatus.fromString(json['status'] as String? ?? 'pending'),
      paymentMethod:
          json['paymentMethod'] as String? ?? json['payment_method'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : json['created_at'] != null
              ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
              : DateTime.now(),
      couponCode: json['couponCode'] as String? ?? json['coupon_code'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((i) => i.toJson()).toList(),
        'branchId': branchId,
        'deliveryAddress': deliveryAddress.toJson(),
        'totalAmount': totalAmount,
        'discountAmount': discountAmount,
        'deliveryFee': deliveryFee,
        'status': status.value,
        'paymentMethod': paymentMethod,
        'createdAt': createdAt.toIso8601String(),
        if (couponCode != null) 'couponCode': couponCode,
        if (notes != null) 'notes': notes,
      };

  OrderModel copyWith({
    String? id,
    List<OrderItemModel>? items,
    String? branchId,
    AddressModel? deliveryAddress,
    double? totalAmount,
    double? discountAmount,
    double? deliveryFee,
    OrderStatus? status,
    String? paymentMethod,
    DateTime? createdAt,
    String? couponCode,
    String? notes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      items: items ?? this.items,
      branchId: branchId ?? this.branchId,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      totalAmount: totalAmount ?? this.totalAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      couponCode: couponCode ?? this.couponCode,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'OrderModel(id: $id, status: ${status.value}, grandTotal: $grandTotal)';
}

// ──────────────────────────────────────────────────────────────────────────────
// Supporting enum
// ──────────────────────────────────────────────────────────────────────────────

enum OrderStatus {
  pending('pending', 'Pending'),
  confirmed('confirmed', 'Confirmed'),
  preparing('preparing', 'Preparing'),
  outForDelivery('out_for_delivery', 'Out for Delivery'),
  delivered('delivered', 'Delivered'),
  cancelled('cancelled', 'Cancelled');

  const OrderStatus(this.value, this.label);

  /// API value (snake_case)
  final String value;

  /// Human-readable label for UI display
  final String label;

  static OrderStatus fromString(String raw) {
    return OrderStatus.values.firstWhere(
      (s) => s.value == raw.toLowerCase() || s.name == raw.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}
