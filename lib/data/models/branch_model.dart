/// Represents a Fuoco restaurant branch location.
class BranchModel {
  const BranchModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.openingTime,
    required this.closingTime,
    this.isOpen = true,
    this.status = BranchStatus.active,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;

  /// Opening time in 24-h "HH:mm" format, e.g. `"11:00"`.
  final String openingTime;

  /// Closing time in 24-h "HH:mm" format, e.g. `"23:00"`.
  final String closingTime;

  /// Whether the branch is currently accepting orders (computed server-side).
  final bool isOpen;

  final BranchStatus status;

  // ──────────────────────────────────────────────
  // Computed helpers
  // ──────────────────────────────────────────────

  /// Computes locally whether the branch should be considered open right now.
  bool get isCurrentlyOpen {
    final now = DateTime.now();
    final openParts = openingTime.split(':');
    final closeParts = closingTime.split(':');
    if (openParts.length != 2 || closeParts.length != 2) return isOpen;

    final openMinutes =
        (int.tryParse(openParts[0]) ?? 0) * 60 + (int.tryParse(openParts[1]) ?? 0);
    final closeMinutes =
        (int.tryParse(closeParts[0]) ?? 0) * 60 + (int.tryParse(closeParts[1]) ?? 0);
    final currentMinutes = now.hour * 60 + now.minute;

    if (closeMinutes > openMinutes) {
      return currentMinutes >= openMinutes && currentMinutes < closeMinutes;
    }
    // Overnight hours (e.g. 23:00–02:00)
    return currentMinutes >= openMinutes || currentMinutes < closeMinutes;
  }

  String get formattedHours {
    String fmt(String t) {
      final parts = t.split(':');
      if (parts.length != 2) return t;
      final h = int.tryParse(parts[0]) ?? 0;
      final m = parts[1];
      final suffix = h >= 12 ? 'PM' : 'AM';
      final displayH = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      return '$displayH:$m $suffix';
    }

    return '${fmt(openingTime)} – ${fmt(closingTime)}';
  }

  // ──────────────────────────────────────────────
  // Serialisation
  // ──────────────────────────────────────────────

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      phone: json['phone'] as String? ?? '',
      openingTime: json['openingTime'] as String? ??
          json['opening_time'] as String? ??
          '00:00',
      closingTime: json['closingTime'] as String? ??
          json['closing_time'] as String? ??
          '23:59',
      isOpen: json['isOpen'] as bool? ?? json['is_open'] as bool? ?? true,
      status: BranchStatus.fromString(
          json['status'] as String? ?? 'active'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'phone': phone,
        'openingTime': openingTime,
        'closingTime': closingTime,
        'isOpen': isOpen,
        'status': status.value,
      };

  BranchModel copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    String? openingTime,
    String? closingTime,
    bool? isOpen,
    BranchStatus? status,
  }) {
    return BranchModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      isOpen: isOpen ?? this.isOpen,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'BranchModel(id: $id, name: $name)';
}

// ──────────────────────────────────────────────────────────────────────────────
// Supporting enum
// ──────────────────────────────────────────────────────────────────────────────

enum BranchStatus {
  active('active'),
  inactive('inactive'),
  comingSoon('coming_soon');

  const BranchStatus(this.value);
  final String value;

  static BranchStatus fromString(String raw) {
    return BranchStatus.values.firstWhere(
      (s) => s.value == raw.toLowerCase(),
      orElse: () => BranchStatus.active,
    );
  }
}
